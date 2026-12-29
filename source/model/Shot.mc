import Toybox.Lang;

enum ShotState {
    STATE_READY,
    STATE_FIRST_DROPS,
    STATE_EXTRACTION,
    STATE_RESULTS
}

// One measured shot. The clock is passed in (milliseconds), the class only does
// the counting. Times are whole seconds and first drops + extraction is always
// exactly the total, so the numbers on the screen add up.
class Shot {
    private var _state as ShotState = STATE_READY;
    private var _startedAt as Number = 0;
    private var _firstDrops as Number = 0;
    private var _total as Number = 0;

    function initialize() {
    }

    function getState() as ShotState { return _state; }
    function getFirstDrops() as Number { return _firstDrops; }
    function getExtraction() as Number { return _total - _firstDrops; }
    function getTotal() as Number { return _total; }

    function isRunning() as Boolean {
        return _state == STATE_FIRST_DROPS || _state == STATE_EXTRACTION;
    }

    // The only button of the measurement: start, first drops, machine off, next shot
    function press(now as Number) as Void {
        tick(now);
        switch (_state) {
            case STATE_READY:
                _startedAt = now;
                _firstDrops = 0;
                _total = 0;
                _state = STATE_FIRST_DROPS;
                break;
            case STATE_FIRST_DROPS:
                _state = STATE_EXTRACTION;
                break;
            case STATE_EXTRACTION:
                _state = STATE_RESULTS;
                break;
            case STATE_RESULTS:
                _firstDrops = 0;
                _total = 0;
                _state = STATE_READY;
                break;
        }
    }

    // Moves the times to now. Returns true when the shown second has changed.
    function tick(now as Number) as Boolean {
        if (!isRunning()) {
            return false;
        }
        var total = (now - _startedAt) / 1000;
        if (total == _total) {
            return false;
        }
        _total = total;
        if (_state == STATE_FIRST_DROPS) {
            _firstDrops = total;
        }
        return true;
    }
}
