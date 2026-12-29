import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

class EasyBrewApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        Settings.moveOldValues();
        var shot = new Shot();
        var view = new EasyBrewView(shot);
        return [view, new EasyBrewDelegate(shot, view)];
    }
}
