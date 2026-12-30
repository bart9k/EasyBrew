import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

typedef ValueCallback as Method(value as Number) as Void;

// Screen for setting one number. The system picker is not used, because it takes its
// background from the watch theme and the text was not readable on some watches.
class ValueInput extends WatchUi.View {
    private var _title as ResourceId;
    private var _suffix as String;
    private var _min as Number;
    private var _max as Number;
    private var _value as Number;

    function initialize(title as ResourceId, min as Number, max as Number, current as Number, suffix as String) {
        View.initialize();
        _title = title;
        _suffix = suffix;
        _min = min;
        _max = max;
        _value = current < min ? min : (current > max ? max : current);
    }

    function getValue() as Number {
        return _value;
    }

    // Up is 1, down is -1
    function move(direction as Number) as Void {
        var value = _value + direction * getStep();
        _value = value < _min ? _min : (value > _max ? _max : value);
        WatchUi.requestUpdate();
    }

    // Confirm and back inside the screen, false when there is nowhere to go
    function next() as Boolean {
        return false;
    }

    function previous() as Boolean {
        return false;
    }

    function getStep() as Number {
        return 1;
    }

    function getRows() as Array<TextRow> {
        var number = new TextRow(format(_value), Graphics.COLOR_WHITE, TextRow.LARGE);
        var mark = getMark(number.text);
        number.setMark(mark[0], mark[1]);
        return [
            new TextRow(Texts.get(_title), Graphics.COLOR_YELLOW, TextRow.MEDIUM),
            number,
            new TextRow(Texts.get(getHint()), Graphics.COLOR_LT_GRAY, TextRow.SMALL)
        ] as Array<TextRow>;
    }

    function format(value as Number) as String {
        return value.toString() + _suffix;
    }

    // Beginning and end of the part which the buttons change now
    function getMark(text as String) as [Number, Number] {
        return [0, text.length() - _suffix.length()];
    }

    // What the start button does now
    function getHint() as ResourceId {
        return Rez.Strings.StartSaves;
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        RowStack.draw(dc, getRows());

        // Only where the value can go
        if (_value < _max) {
            RowStack.drawArrow(dc, true);
        }
        if (_value > _min) {
            RowStack.drawArrow(dc, false);
        }
    }
}

// Delay before the measurement, 0 is shown as a word
class DelayInput extends ValueInput {

    function initialize(current as Number) {
        ValueInput.initialize(Rez.Strings.StartDelay, 0, Settings.START_DELAY_HIGHEST, current, " s");
    }

    function format(value as Number) as String {
        return value == 0 ? Texts.get(Rez.Strings.Off) : ValueInput.format(value);
    }

    function getMark(text as String) as [Number, Number] {
        return getValue() == 0 ? [0, text.length()] : ValueInput.getMark(text);
    }
}

// Value in tenths: first whole numbers, after confirming tenths
class TenthsInput extends ValueInput {
    private var _tenths as Boolean = false;
    private var _unit as String;

    function initialize(title as ResourceId, min as Number, max as Number, current as Number, suffix as String) {
        ValueInput.initialize(title, min, max, current, suffix);
        _unit = suffix;
    }

    function getStep() as Number {
        return _tenths ? 1 : 10;
    }

    function next() as Boolean {
        return setTenths(true);
    }

    function previous() as Boolean {
        return setTenths(false);
    }

    function format(value as Number) as String {
        return (value / 10) + "." + (value % 10) + _unit;
    }

    function getMark(text as String) as [Number, Number] {
        var end = text.length() - _unit.length();
        return _tenths ? [end - 1, end] : [0, end - 2];
    }

    function getHint() as ResourceId {
        return _tenths ? Rez.Strings.StartSaves : Rez.Strings.StartNext;
    }

    private function setTenths(tenths as Boolean) as Boolean {
        if (_tenths == tenths) {
            return false;
        }
        _tenths = tenths;
        WatchUi.requestUpdate();
        return true;
    }
}

// Buttons: up, down (hold to go faster), start confirms, back cancels.
// Touch: tap or hold the upper or the lower part, swipe, tap the middle to confirm.
class ValueInputDelegate extends WatchUi.BehaviorDelegate {
    private const REPEAT_MS = 100;
    private const REPEAT_AFTER = 5;

    private var _input as ValueInput;
    private var _callback as ValueCallback;
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _direction as Number = 0;
    private var _ticks as Number = 0;

    function initialize(input as ValueInput, callback as ValueCallback) {
        BehaviorDelegate.initialize();
        _input = input;
        _callback = callback;
    }

    function onKey(event as KeyEvent) as Boolean {
        var repeated = _ticks > REPEAT_AFTER;
        stopRepeat();
        switch (event.getKey()) {
            case WatchUi.KEY_ENTER:
                confirm();
                return true;
            case WatchUi.KEY_UP:
                if (!repeated) {
                    _input.move(1);
                }
                return true;
            case WatchUi.KEY_DOWN:
                if (!repeated) {
                    _input.move(-1);
                }
                return true;
        }
        return false;
    }

    function onKeyPressed(event as KeyEvent) as Boolean {
        if (event.getKey() == WatchUi.KEY_UP) {
            startRepeat(1);
        } else if (event.getKey() == WatchUi.KEY_DOWN) {
            startRepeat(-1);
        }
        return false;
    }

    function onKeyReleased(event as KeyEvent) as Boolean {
        _timer.stop();
        return false;
    }

    // Holding UP is the menu button on many watches
    function onMenu() as Boolean {
        return true;
    }

    function onTap(event as ClickEvent) as Boolean {
        var direction = getDirection(event);
        if (direction == 0) {
            confirm();
        } else {
            _input.move(direction);
        }
        return true;
    }

    function onHold(event as ClickEvent) as Boolean {
        startRepeat(getDirection(event));
        return true;
    }

    function onRelease(event as ClickEvent) as Boolean {
        stopRepeat();
        return true;
    }

    function onSwipe(event as SwipeEvent) as Boolean {
        if (event.getDirection() == WatchUi.SWIPE_UP) {
            _input.move(1);
            return true;
        }
        if (event.getDirection() == WatchUi.SWIPE_DOWN) {
            _input.move(-1);
            return true;
        }
        return false;
    }

    function onBack() as Boolean {
        stopRepeat();
        if (!_input.previous()) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
        return true;
    }

    function onRepeat() as Void {
        _ticks++;
        if (_ticks > REPEAT_AFTER) {
            _input.move(_direction);
        }
    }

    // The callback closes the screen, it may want to show another one instead
    private function confirm() as Void {
        if (!_input.next()) {
            _callback.invoke(_input.getValue());
        }
    }

    private function getDirection(event as ClickEvent) as Number {
        var y = event.getCoordinates()[1];
        var third = System.getDeviceSettings().screenHeight / 3;
        return y < third ? 1 : (y > 2 * third ? -1 : 0);
    }

    private function startRepeat(direction as Number) as Void {
        stopRepeat();
        if (direction != 0) {
            _direction = direction;
            _timer.start(method(:onRepeat), REPEAT_MS, true);
        }
    }

    private function stopRepeat() as Void {
        _timer.stop();
        _ticks = 0;
    }
}
