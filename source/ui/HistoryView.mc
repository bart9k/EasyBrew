import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;
import Toybox.WatchUi;

// The last shots, one on a page
class HistoryView extends WatchUi.View {
    private var _shots as Array<ShotRecord>;
    private var _page as Number = 0;

    function initialize() {
        View.initialize();
        _shots = ShotHistory.getAll();
    }

    // 1 is an older shot, -1 a newer one
    function turnPage(direction as Number) as Void {
        var page = _page + direction;
        if (page >= 0 && page < _shots.size()) {
            _page = page;
            WatchUi.requestUpdate();
        }
    }

    function getRows() as Array<TextRow> {
        if (_shots.size() == 0) {
            return [new TextRow(Texts.get(Rez.Strings.NoShots), Graphics.COLOR_WHITE, TextRow.MEDIUM)] as Array<TextRow>;
        }
        var shot = _shots[_page];
        var recipe = Settings.formatTenths(shot.dose) + " g";
        if (shot.grind > 0) {
            recipe += ", " + Texts.get(Rez.Strings.GrindShort) + " " + Settings.formatTenths(shot.grind);
        }
        var title = (_page + 1) + "/" + _shots.size() + " " + formatWhen(shot.time);
        return ShotRows.build(title, shot, [Advice.getVerdict(shot.getAdvice()), recipe] as Array<String>);
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();
        RowStack.draw(dc, getRows());

        // Arrows only where there is another shot
        if (_page > 0) {
            RowStack.drawArrow(dc, true);
        }
        if (_page < _shots.size() - 1) {
            RowStack.drawArrow(dc, false);
        }
    }

    // Time for today's shots, date for the older ones
    private function formatWhen(time as Number) as String {
        var moment = new Time.Moment(time);
        var when = Gregorian.info(moment, Time.FORMAT_MEDIUM);
        if (moment.lessThan(Time.today())) {
            return when.day + " " + when.month;
        }
        if (System.getDeviceSettings().is24Hour) {
            return when.hour + ":" + when.min.format("%02d");
        }
        return ((when.hour + 11) % 12 + 1) + ":" + when.min.format("%02d") + (when.hour < 12 ? " am" : " pm");
    }
}

class HistoryDelegate extends WatchUi.BehaviorDelegate {
    private var _view as HistoryView;

    function initialize(view as HistoryView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.turnPage(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.turnPage(-1);
        return true;
    }
}
