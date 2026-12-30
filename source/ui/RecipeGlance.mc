import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Row in the list of glances: name of the app and the recipe, e.g. "18 g -> 36 g".
// The watch gives it only a little memory, so it uses nothing but the settings.
(:glance)
class RecipeGlance extends WatchUi.GlanceView {

    function initialize() {
        GlanceView.initialize();
    }

    function onUpdate(dc as Dc) as Void {
        // The app may have changed them since the last time
        Settings.forget();
        var dose = Settings.formatTenths(Settings.getDose()) + " g";
        var yield = Settings.getYield() + " " + Settings.getYieldUnit();
        var align = Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER;
        var font = Graphics.FONT_GLANCE;
        var top = dc.getHeight() * 28 / 100;
        var bottom = dc.getHeight() * 72 / 100;

        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(0, top, font, WatchUi.loadResource(Rez.Strings.AppName) as String, align);
        dc.drawText(0, bottom, font, dose, align);

        // The fonts do not have an arrow
        var size = dc.getFontHeight(font) / 5;
        var start = dc.getTextWidthInPixels(dose, font) + size;
        var end = start + 4 * size;
        dc.setPenWidth(2);
        dc.drawLine(start, bottom, end, bottom);
        dc.drawLine(end - size, bottom - size, end, bottom);
        dc.drawLine(end - size, bottom + size, end, bottom);
        dc.drawText(end + size, bottom, font, yield, align);
    }
}
