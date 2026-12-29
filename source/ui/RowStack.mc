import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// One line of text on the main screen
class TextRow {
    enum Size {
        SMALL,
        MEDIUM,
        LARGE,
        NUMBER
    }

    var text as String;
    var arrowTo as String?;
    var color as ColorType;
    var size as Size;

    private var _markFrom as Number = 0;
    private var _markTo as Number = 0;

    function initialize(rowText as String, rowColor as ColorType, rowSize as Size) {
        text = rowText;
        color = rowColor;
        size = rowSize;
    }

    // Draws "text -> value". The arrow is a shape, not every watch font has the character.
    function setArrowTo(value as String) as Void {
        arrowTo = value;
    }

    // Only the characters between these two positions are in the row color, the others
    // are gray. Watches without gray show them in a box instead.
    function setMark(from as Number, to as Number) as Void {
        _markFrom = from;
        _markTo = to;
    }

    function getLength() as Number {
        var target = arrowTo;
        return target == null ? text.length() : text.length() + 1 + target.length();
    }

    // Fonts from the biggest one that suits this row to the smallest
    function getFonts() as Array<FontDefinition> {
        switch (size) {
            case NUMBER:
                return [Graphics.FONT_NUMBER_THAI_HOT, Graphics.FONT_NUMBER_HOT,
                    Graphics.FONT_NUMBER_MEDIUM, Graphics.FONT_NUMBER_MILD] as Array<FontDefinition>;
            case LARGE:
                return [Graphics.FONT_LARGE, Graphics.FONT_MEDIUM, Graphics.FONT_SMALL,
                    Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<FontDefinition>;
            case MEDIUM:
                return [Graphics.FONT_SMALL, Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<FontDefinition>;
            default:
                return [Graphics.FONT_TINY, Graphics.FONT_XTINY] as Array<FontDefinition>;
        }
    }

    function getArrowWidth(dc as Dc, font as FontDefinition) as Number {
        return arrowTo == null ? 0 : dc.getFontHeight(font);
    }

    function getWidth(dc as Dc, font as FontDefinition) as Number {
        var width = dc.getTextWidthInPixels(text, font);
        var target = arrowTo;
        if (target != null) {
            width += getArrowWidth(dc, font) + dc.getTextWidthInPixels(target, font);
        }
        return width;
    }

    function draw(dc as Dc, centerX as Number, top as Number, font as FontDefinition) as Void {
        var x = centerX - getWidth(dc, font) / 2;
        dc.drawText(x, top, font, text, Graphics.TEXT_JUSTIFY_LEFT);
        if (_markTo > _markFrom) {
            drawMark(dc, x, top, font);
        }

        var target = arrowTo;
        if (target == null) {
            return;
        }
        x += dc.getTextWidthInPixels(text, font);
        var width = getArrowWidth(dc, font);
        var head = width / 6;
        var y = top + dc.getFontHeight(font) / 2;
        var left = x + width / 5;
        var right = x + width - width / 5;
        dc.setPenWidth(width > 40 ? 4 : 2);
        dc.drawLine(left, y, right, y);
        dc.drawLine(right - head, y - head, right, y);
        dc.drawLine(right - head, y + head, right, y);
        dc.drawText(x + width, top, font, target, Graphics.TEXT_JUSTIFY_LEFT);
    }

    private function drawMark(dc as Dc, x as Number, top as Number, font as FontDefinition) as Void {
        var marked = text.substring(_markFrom, _markTo) as String;
        var before = text.substring(0, _markFrom) as String;
        var left = x + dc.getTextWidthInPixels(before, font);
        var width = dc.getTextWidthInPixels(marked, font);
        if (Display.HAS_GRAY) {
            dc.setColor(Graphics.COLOR_LT_GRAY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, top, font, text, Graphics.TEXT_JUSTIFY_LEFT);
            dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        } else {
            dc.fillRectangle(left - 1, top, width + 2, dc.getFontHeight(font));
            dc.setColor(Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
        }
        dc.drawText(left, top, font, marked, Graphics.TEXT_JUSTIFY_LEFT);
    }
}

// Where and how big one row is
class RowPlace {
    var font as FontDefinition;
    var centerX as Number;
    var top as Number;

    function initialize(rowFont as FontDefinition, rowCenterX as Number, rowTop as Number) {
        font = rowFont;
        centerX = rowCenterX;
        top = rowTop;
    }
}

// Puts rows under each other in the middle of the screen. Picks the biggest fonts
// that fit, also on round screens and next to the small Instinct window.
module RowStack {
    const SMALLEST = 4;

    function draw(dc as Dc, rows as Array<TextRow>) as Void {
        drawLayout(dc, rows, findLayout(dc, rows), null);
    }

    function findLayout(dc as Dc, rows as Array<TextRow>) as Array<RowPlace> {
        var steps = findSteps(dc, rows);
        var top = findTop(dc, rows, steps);
        if (top == null) {
            top = getCenteredTop(dc, rows, steps);
        }

        var places = [] as Array<RowPlace>;
        for (var i = 0; i < rows.size(); i++) {
            var font = getFont(rows[i], steps);
            var height = dc.getFontHeight(font);
            var bounds = getBounds(dc, top, height);
            places.add(new RowPlace(font, (bounds[0] + bounds[1]) / 2, top));
            top += height;
        }
        return places;
    }

    // The color is for all rows, with null each row has its own
    function drawLayout(dc as Dc, rows as Array<TextRow>, places as Array<RowPlace>, color as ColorType?) as Void {
        var mono = isInstinct();
        for (var i = 0; i < rows.size(); i++) {
            var place = places[i];
            var rowColor = mono ? Graphics.COLOR_WHITE : rows[i].color;
            dc.setColor(color != null ? color : rowColor, Graphics.COLOR_TRANSPARENT);
            rows[i].draw(dc, place.centerX, place.top, place.font);
        }
    }

    // Small triangle at the top or at the bottom edge
    function drawArrow(dc as Dc, up as Boolean) as Void {
        var height = dc.getHeight();
        var x = (height < dc.getWidth() ? height : dc.getWidth()) / 2;
        var size = height / 16;
        var tip = up ? size : height - size;
        var base = up ? tip + size : tip - size;
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.fillPolygon([[x, tip], [x + size, base], [x - size, base]] as Array<Point2D>);
    }

    // How many times the fonts have to get smaller, until everything fits.
    // The last step is used even if it does not.
    function findSteps(dc as Dc, rows as Array<TextRow>) as Number {
        var steps = 0;
        while (steps < SMALLEST && findTop(dc, rows, steps) == null) {
            steps++;
        }
        return steps;
    }

    // Where the first row starts, null when the rows do not fit. Rows are in the middle,
    // on watches with the window in the corner they may move a bit to get around it.
    function findTop(dc as Dc, rows as Array<TextRow>, steps as Number) as Number? {
        var center = getCenteredTop(dc, rows, steps);
        var farthest = getWindow() == null ? 0 : center;
        for (var move = 0; center >= 0 && move <= farthest; move++) {
            if (fits(dc, rows, steps, center + move)) {
                return center + move;
            }
            if (fits(dc, rows, steps, center - move)) {
                return center - move;
            }
        }
        return null;
    }

    function getFont(row as TextRow, steps as Number) as FontDefinition {
        var fonts = row.getFonts();
        return fonts[steps < fonts.size() ? steps : fonts.size() - 1];
    }

    function getCenteredTop(dc as Dc, rows as Array<TextRow>, steps as Number) as Number {
        var height = 0;
        for (var i = 0; i < rows.size(); i++) {
            height += dc.getFontHeight(getFont(rows[i], steps));
        }
        return (dc.getHeight() - height) / 2;
    }

    function fits(dc as Dc, rows as Array<TextRow>, steps as Number, top as Number) as Boolean {
        for (var i = 0; i < rows.size(); i++) {
            var font = getFont(rows[i], steps);
            var height = dc.getFontHeight(font);
            var bounds = getBounds(dc, top, height);
            if (rows[i].getWidth(dc, font) > bounds[1] - bounds[0]) {
                return false;
            }
            top += height;
        }
        return true;
    }

    // Left and right edge usable for a line of text at this height
    function getBounds(dc as Dc, top as Number, height as Number) as [Number, Number] {
        var width = dc.getWidth();

        // Letters do not fill the whole line height
        var inset = height / 5;
        var textTop = top + inset;
        var textBottom = top + height - inset;

        if (System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_RECTANGLE) {
            return [0, width];
        }

        var middle = dc.getHeight() / 2;
        var radius = middle;
        if (isInstinct()) {
            // A square with corners cut by a bigger circle. On the 2S only the window
            // reaches further to the right than the square.
            width = dc.getHeight();
            radius = middle * 113 / 100;
        }
        var above = middle - textTop;
        var below = textBottom - middle;
        var half = halfChord(radius, above > below ? above : below);
        var left = width / 2 - half;
        var right = width / 2 + half;
        left = left < 0 ? 0 : left;
        right = right > width ? width : right;

        var window = getWindow();
        if (window != null) {
            // The window has a frame about a fifth of its size wide
            var windowRadius = window[2] / 2;
            var frameRadius = windowRadius + window[2] / 5 + 1;
            var centerX = window[0] + windowRadius;
            var fromWindow = textTop - (window[1] + windowRadius);
            var edge = centerX - halfChord(frameRadius, fromWindow < 0 ? 0 : fromWindow);
            if (fromWindow < frameRadius && edge < right) {
                right = edge;
            }
        }
        return [left, right];
    }

    // Half of the circle width at this distance from its center
    function halfChord(radius as Number, distance as Number) as Number {
        return distance >= radius ? 0 : Math.sqrt(radius * radius - distance * distance).toNumber();
    }

    // Left, top and size of the small round window in the corner of the Instinct 2.
    // Not type checked: the fields do not exist on older watches, which never get past "has".
    (:typecheck(false))
    function getWindow() as [Number, Number, Number]? {
        if (WatchUi has :getSubscreen) {
            var window = WatchUi.getSubscreen();
            if (window != null) {
                return [window.x, window.y, window.height];
            }
        }
        return null;
    }

    // Of the supported watches, only the Instinct family has this shape and it shows
    // just black and white
    function isInstinct() as Boolean {
        return System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_SEMI_OCTAGON;
    }
}
