import Toybox.Lang;

enum ShotState {
    STATE_READY,
    STATE_COUNTDOWN,
    STATE_FIRST_DROPS,
    STATE_EXTRACTION,
    STATE_RESULTS
}

// One measured shot. The clock is passed in (milliseconds), the class only does
// the counting. Each phase counts whole seconds from its own button press, and the
// total is their sum, so the numbers on the screen always add up.
class Shot {
    private var _state as ShotState = STATE_READY;
    // Start of the current phase, during the countdown it is in the future
    private var _phaseStart as Number = 0;
    private var _countdown as Number = 0;
    private var _afterCountdown as Boolean = false;
    private var _firstDrops as Number = 0;
    private var _extraction as Number = 0;

    function initialize() {
    }

    function getState() as ShotState { return _state; }
    function getCountdown() as Number { return _countdown; }
    function getFirstDrops() as Number { return _firstDrops; }
    function getExtraction() as Number { return _extraction; }
    function getTotal() as Number { return _firstDrops + _extraction; }

    // The countdown or the measurement
    function isRunning() as Boolean {
        return _state == STATE_COUNTDOWN || isMeasuring();
    }

    function isMeasuring() as Boolean {
        return _state == STATE_FIRST_DROPS || _state == STATE_EXTRACTION;
    }

    // The first second after the countdown, when the machine goes on
    function isCountdownOver() as Boolean {
        return _afterCountdown && _state == STATE_FIRST_DROPS && _firstDrops == 0;
    }

    // The measurement begins after the delay in seconds, with 0 right away
    function start(now as Number, delay as Number) as Void {
        reset();
        _phaseStart = now + delay * 1000;
        _countdown = delay;
        _afterCountdown = delay > 0;
        _state = delay > 0 ? STATE_COUNTDOWN : STATE_FIRST_DROPS;
    }

    // The button during the measurement: first drops, machine off
    function press(now as Number) as Void {
        if (!isMeasuring()) {
            return;
        }
        tick(now);
        if (_state == STATE_FIRST_DROPS) {
            _phaseStart = now;
            _state = STATE_EXTRACTION;
        } else {
            _state = STATE_RESULTS;
        }
    }

    // Cancels the countdown or leaves the results
    function reset() as Void {
        _countdown = 0;
        _firstDrops = 0;
        _extraction = 0;
        _state = STATE_READY;
    }

    // Moves the times to now. Returns true when the shown second has changed.
    function tick(now as Number) as Boolean {
        if (!isRunning()) {
            return false;
        }
        var elapsed = now - _phaseStart;
        if (_state == STATE_COUNTDOWN) {
            if (elapsed < 0) {
                var countdown = (999 - elapsed) / 1000;
                var changed = countdown != _countdown;
                _countdown = countdown;
                return changed;
            }
            _countdown = 0;
            _state = STATE_FIRST_DROPS;
            _firstDrops = elapsed / 1000;
            return true;
        }
        var seconds = elapsed / 1000;
        if (_state == STATE_FIRST_DROPS) {
            var changed = seconds != _firstDrops;
            _firstDrops = seconds;
            return changed;
        }
        var changed = seconds != _extraction;
        _extraction = seconds;
        return changed;
    }

    // Milliseconds until the shown second changes
    function getTimeToNextSecond(now as Number) as Number {
        var elapsed = now - _phaseStart;
        if (elapsed < 0) {
            var rest = -elapsed % 1000;
            return rest == 0 ? 1000 : rest;
        }
        return 1000 - elapsed % 1000;
    }
}
