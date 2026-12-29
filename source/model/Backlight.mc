import Toybox.Attention;
import Toybox.Lang;

// Keeps the display lit during the countdown and the measurement. The system turns it
// off after its own timeout, so it has to be asked again every second. When nobody asks
// any more, the normal behavior is back.
module Backlight {
    // A forgotten timer must not drain the battery
    const LONGEST_MS = 300000;

    var _start as Number = 0;
    var _allowed as Boolean = false;

    function start(now as Number) as Void {
        _start = now;
        _allowed = true;
        keepOn(now);
    }

    // AMOLED watches throw an exception when the display is lit for too long, in the
    // simulator after 45 seconds of asking. From then on the display is left to the
    // system until the next shot and turns off after its usual timeout.
    function keepOn(now as Number) as Void {
        if (!_allowed) {
            return;
        }
        if (now - _start > LONGEST_MS || !(Attention has :backlight)) {
            _allowed = false;
            return;
        }
        try {
            Attention.backlight(true);
        } catch (e instanceof Lang.Exception) {
            _allowed = false;
        }
    }

    function isAllowed() as Boolean {
        return _allowed;
    }
}
