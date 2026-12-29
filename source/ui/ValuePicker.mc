import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

typedef ValueCallback as Method(value as Number) as Void;

// Column with whole numbers from min to max
class NumberFactory extends WatchUi.PickerFactory {
    private var _min as Number;
    private var _max as Number;
    private var _suffix as String;

    function initialize(min as Number, max as Number, suffix as String) {
        PickerFactory.initialize();
        _min = min;
        _max = max;
        _suffix = suffix;
    }

    function getSize() as Number {
        return _max - _min + 1;
    }

    function getValue(index as Number) as Object? {
        return _min + index;
    }

    function getDrawable(index as Number, selected as Boolean) as Drawable? {
        return pickerText((_min + index).toString() + _suffix, Graphics.FONT_MEDIUM, WatchUi.LAYOUT_VALIGN_CENTER);
    }
}

class ValuePicker extends WatchUi.Picker {

    function initialize(title as ResourceId, pattern as Array<PickerFactory or Drawable>, defaults as Array<Number>) {
        Picker.initialize({
            :title => pickerText(WatchUi.loadResource(title) as String, Graphics.FONT_TINY, WatchUi.LAYOUT_VALIGN_BOTTOM),
            :pattern => pattern,
            :defaults => defaults
        });
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_BLACK);
        dc.clear();
        Picker.onUpdate(dc);
    }
}

// Passes one number to the callback. Two columns are whole number and tenths.
class ValuePickerDelegate extends WatchUi.PickerDelegate {
    private var _callback as ValueCallback;

    function initialize(callback as ValueCallback) {
        PickerDelegate.initialize();
        _callback = callback;
    }

    // The callback closes the picker, it may want to show another one instead
    function onAccept(values as Array) as Boolean {
        var value = values[0] as Number;
        if (values.size() > 1) {
            value = value * 10 + (values[values.size() - 1] as Number);
        }
        _callback.invoke(value);
        return true;
    }

    function onCancel() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}

function pickerText(text as String, font as FontDefinition, vertical as Number) as Text {
    return new WatchUi.Text({
        :text => text,
        :color => Graphics.COLOR_WHITE,
        :font => font,
        :locX => WatchUi.LAYOUT_HALIGN_CENTER,
        :locY => vertical
    });
}

// Picker for one whole number
function numberPicker(title as ResourceId, min as Number, max as Number, current as Number, suffix as String) as ValuePicker {
    var start = current < min ? min : (current > max ? max : current);
    return new ValuePicker(title, [new NumberFactory(min, max, suffix)] as Array<PickerFactory or Drawable>,
        [start - min] as Array<Number>);
}

// Picker for the grinder setting, value is in tenths
function grindPicker(current as Number) as ValuePicker {
    return new ValuePicker(Rez.Strings.GrindTitle, [
        new NumberFactory(0, 99, ""),
        pickerText(".", Graphics.FONT_MEDIUM, WatchUi.LAYOUT_VALIGN_CENTER),
        new NumberFactory(0, 9, "")
    ] as Array<PickerFactory or Drawable>, [current / 10, 0, current % 10] as Array<Number>);
}
