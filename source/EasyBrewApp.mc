import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

(:glance)
class EasyBrewApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    (:typecheck(disableGlanceCheck))
    function getInitialView() as [Views] or [Views, InputDelegates] {
        Settings.moveOldValues();
        var shot = new Shot();
        var view = new EasyBrewView(shot);
        return [view, new EasyBrewDelegate(shot, view)];
    }

    // Puts the app also in the list which opens from the watch face. Since Connect IQ 4
    // the list has only the apps with their own glance, the others are among activities.
    function getGlanceView() as [GlanceView] or [GlanceView, GlanceViewDelegate] or Null {
        return [new RecipeGlance()];
    }
}
