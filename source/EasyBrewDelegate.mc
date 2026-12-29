import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;
import Toybox.Timer;
import Toybox.WatchUi;

class EasyBrewDelegate extends WatchUi.BehaviorDelegate {
    // More often than once a second, so that the shown second is never late
    private const TICK_MS = 200;

    private var _shot as Shot;
    private var _view as EasyBrewView;
    private var _timer as Timer.Timer = new Timer.Timer();

    function initialize(shot as Shot, view as EasyBrewView) {
        BehaviorDelegate.initialize();
        _shot = shot;
        _view = view;
    }

    function onSelect() as Boolean {
        _shot.press(System.getTimer());

        if (_shot.getState() == STATE_FIRST_DROPS) {
            _timer.start(method(:onTick), TICK_MS, true);
        } else if (_shot.getState() == STATE_RESULTS) {
            _timer.stop();
            _view.prepareResults();
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onMenu() as Boolean {
        return openSettings();
    }

    function onNextPage() as Boolean {
        return openSettings();
    }

    function onPreviousPage() as Boolean {
        return openSettings();
    }

    function onTick() as Void {
        var before = getPhaseTime();
        if (!_shot.tick(System.getTimer())) {
            return;
        }
        var now = getPhaseTime();
        var extraction = _shot.getState() == STATE_EXTRACTION;
        var min = extraction ? Settings.getExtractionMin() : Settings.getFirstDropsMin();
        var max = extraction ? Settings.getExtractionMax() : Settings.getFirstDropsMax();

        if (reached(min, before, now) || reached(max, before, now)) {
            buzz();
        }
        WatchUi.requestUpdate();
    }

    private function getPhaseTime() as Number {
        return _shot.getState() == STATE_EXTRACTION ? _shot.getExtraction() : _shot.getFirstDrops();
    }

    private function reached(limit as Number, before as Number, now as Number) as Boolean {
        return before < limit && limit <= now;
    }

    private function buzz() as Void {
        if (Attention has :vibrate) {
            Attention.vibrate([new Attention.VibeProfile(50, 500)] as Array<Attention.VibeProfile>);
        }
    }

    // Settings stay closed during the measurement, a stray touch must not cover the timer
    private function openSettings() as Boolean {
        if (!_shot.isRunning()) {
            var menu = new SettingsMenu();
            WatchUi.pushView(menu, new SettingsMenuDelegate(menu), WatchUi.SLIDE_UP);
        }
        return true;
    }
}
