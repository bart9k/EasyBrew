import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Menu with rows closer to each other than in the system one. Buttons, touch and
// scrolling are still done by the system.
class CompactMenu extends WatchUi.CustomMenu {

    function initialize(title as ResourceId, focus as Number) {
        // Next to the small Instinct window, the first row is under it
        var window = RowStack.getWindow();
        CustomMenu.initialize(getRowHeight(), Graphics.COLOR_BLACK, {
            :title => new WatchUi.Text({
                :text => Texts.get(title),
                :color => RowStack.isInstinct() ? Graphics.COLOR_WHITE : Graphics.COLOR_YELLOW,
                :font => Graphics.FONT_TINY,
                :justification => Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER,
                :locX => window == null ? WatchUi.LAYOUT_HALIGN_CENTER : window[0] / 2,
                :locY => WatchUi.LAYOUT_VALIGN_CENTER
            }),
            :focus => focus
        });
    }

    // At least a sixth of the display, so that a finger hits the right row
    static function getRowHeight() as Number {
        var text = Graphics.getFontHeight(Graphics.FONT_SMALL);
        var sixth = System.getDeviceSettings().screenHeight / 6;
        return text > sixth ? text : sixth;
    }
}

// One line of text. The chosen one is bigger and white, the others are gray.
// Watches without gray show the chosen one in a box.
class CompactMenuItem extends WatchUi.CustomMenuItem {
    private var _text as String;
    private var _line as Boolean;

    // The line above the item separates groups of related items
    function initialize(id as Symbol, text as String, line as Boolean) {
        CustomMenuItem.initialize(id, {});
        _text = text;
        _line = line;
    }

    function setText(text as String) as Void {
        _text = text;
    }

    function getText() as String {
        return _text;
    }

    function draw(dc as Dc) as Void {
        var focused = isFocused();
        var color = focused || !Display.HAS_GRAY ? Graphics.COLOR_WHITE : Graphics.COLOR_LT_GRAY;
        dc.setColor(color, Graphics.COLOR_BLACK);
        dc.clear();
        if (_line) {
            dc.fillRectangle(dc.getWidth() / 5, 0, dc.getWidth() * 3 / 5, dc.getWidth() / 200 + 1);
        }
        if (focused && !Display.HAS_GRAY) {
            dc.fillRectangle(0, 0, dc.getWidth(), dc.getHeight());
            color = Graphics.COLOR_BLACK;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(dc.getWidth() / 2, dc.getHeight() / 2, getFont(dc, focused), _text,
            Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // The biggest font in which the text fits on the line
    function getFont(dc as Dc, focused as Boolean) as FontDefinition {
        var fonts = [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<FontDefinition>;
        for (var i = focused ? 0 : 1; i < fonts.size(); i++) {
            if (dc.getTextWidthInPixels(_text, fonts[i]) <= dc.getWidth()) {
                return fonts[i];
            }
        }
        return Graphics.FONT_XTINY;
    }
}
