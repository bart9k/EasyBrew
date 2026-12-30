import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class EasyBrewDelegate extends WatchUi.BehaviorDelegate {
    private const SHORTEST_TIMER_MS = 50;
    // Makes sure that the timer comes after the second has changed, not just before
    private const TIMER_MARGIN_MS = 5;

    private var _shot as Shot;
    private var _view as EasyBrewView;
    private var _timer as Timer.Timer = new Timer.Timer();
    private var _handledOnPress as Boolean = false;

    function initialize(shot as Shot, view as EasyBrewView) {
        BehaviorDelegate.initialize();
        _shot = shot;
        _view = view;
    }

    // Only the button controls the measurement. "onSelect" is not used, because it is
    // called also for a tap on the display and only after the button is released.
    function onKeyPressed(event as KeyEvent) as Boolean {
        _handledOnPress = false;
        // The results open a question, which must not get the release of this press
        if (event.getKey() != WatchUi.KEY_ENTER || _shot.getState() == STATE_RESULTS) {
            return false;
        }
        _handledOnPress = true;
        pressStart(System.getTimer());
        return true;
    }

    function onKey(event as KeyEvent) as Boolean {
        if (event.getKey() != WatchUi.KEY_ENTER) {
            return false;
        }
        if (!_handledOnPress) {
            pressStart(System.getTimer());
        }
        _handledOnPress = false;
        return true;
    }

    function onTap(event as ClickEvent) as Boolean {
        return true;
    }

    // Swipe to the right closes the app, that must not happen during the measurement
    function onSwipe(event as SwipeEvent) as Boolean {
        return _shot.isMeasuring();
    }

    // From the countdown and from the results back to Ready, from there out of the app.
    // The finished shot is already saved.
    function onBack() as Boolean {
        if (_shot.getState() == STATE_COUNTDOWN || _shot.getState() == STATE_RESULTS) {
            _timer.stop();
            _shot.reset();
            WatchUi.requestUpdate();
            return true;
        }
        return false;
    }

    function onMenu() as Boolean {
        return openSettings();
    }

    function onNextPage() as Boolean {
        return openSettings();
    }

    function onPreviousPage() as Boolean {
        if (!_shot.isRunning()) {
            var view = new HistoryView();
            WatchUi.pushView(view, new HistoryDelegate(view), WatchUi.SLIDE_DOWN);
        }
        return true;
    }

    function pressStart(now as Number) as Void {
        switch (_shot.getState()) {
            case STATE_READY:
                _shot.start(now, Settings.getStartDelay());
                Backlight.start(now);
                if (_shot.isMeasuring()) {
                    buzz();
                }
                break;
            case STATE_RESULTS:
                WatchUi.pushView(new WatchUi.Confirmation(Texts.get(Rez.Strings.NewShotQuestion)),
                    new NewShotDelegate(_shot), WatchUi.SLIDE_LEFT);
                return;
            default:
                // Does nothing during the countdown
                _shot.press(now);
                break;
        }
        if (_shot.getState() == STATE_RESULTS) {
            _timer.stop();
            _view.showResults(ShotHistory.add(_shot));
        } else {
            scheduleTick(now);
        }
        WatchUi.requestUpdate();
    }

    function onTick() as Void {
        var now = System.getTimer();
        var state = _shot.getState();
        var before = getPhaseTime();
        if (_shot.tick(now)) {
            WatchUi.requestUpdate();
            if (_shot.getState() != state || isLimitReached(before, getPhaseTime())) {
                buzz();
            }
        }
        if (_shot.isRunning()) {
            Backlight.keepOn(now);
            scheduleTick(now);
        }
    }

    // One timer for each second, right when the shown number changes
    private function scheduleTick(now as Number) as Void {
        var delay = _shot.getTimeToNextSecond(now) + TIMER_MARGIN_MS;
        _timer.stop();
        _timer.start(method(:onTick), delay < SHORTEST_TIMER_MS ? SHORTEST_TIMER_MS : delay, false);
    }

    private function getPhaseTime() as Number {
        return _shot.getState() == STATE_EXTRACTION ? _shot.getExtraction() : _shot.getFirstDrops();
    }

    // Beginning or end of the range of the current phase
    private function isLimitReached(before as Number, now as Number) as Boolean {
        var extraction = _shot.getState() == STATE_EXTRACTION;
        var min = extraction ? Settings.getExtractionMin() : Settings.getFirstDropsMin();
        var max = extraction ? Settings.getExtractionMax() : Settings.getFirstDropsMax();
        return _shot.isMeasuring() && (before < min && min <= now || before < max && max <= now);
    }

    private function buzz() as Void {
        if (Settings.isVibrationOn() && Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(100, 300)] as Array<Attention.VibeProfile>);
        }
    }

    // Other screens stay closed during the measurement, a stray touch must not cover the timer
    private function openSettings() as Boolean {
        if (!_shot.isRunning()) {
            var menu = new SettingsMenu();
            WatchUi.pushView(menu, new SettingsMenuDelegate(menu), WatchUi.SLIDE_UP);
        }
        return true;
    }
}

class NewShotDelegate extends WatchUi.ConfirmationDelegate {
    private var _shot as Shot;

    function initialize(shot as Shot) {
        ConfirmationDelegate.initialize();
        _shot = shot;
    }

    function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _shot.reset();
            WatchUi.requestUpdate();
        }
        return true;
    }
}
