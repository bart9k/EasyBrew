import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

class EasyBrewView extends WatchUi.View {
    private var _shot as Shot;
    private var _resultRows as Array<TextRow> = [] as Array<TextRow>;

    function initialize(shot as Shot) {
        View.initialize();
        _shot = shot;
    }

    // Results belong to the finished shot. They are built once, so changing the
    // dose or the grind for the next shot does not rewrite them.
    function prepareResults() as Void {
        var total = _shot.getTotal();
        var min = Settings.getTotalMin();
        var max = Settings.getTotalMax();
        var dose = Settings.getDose();
        var basket = Settings.getBasket();
        var kind = Advice.decide(total, min, max, dose, basket);
        var advice = Advice.getLines(kind, dose, basket, Settings.getGrind());

        _resultRows = [
            new TextRow(text(Rez.Strings.Results), Graphics.COLOR_YELLOW, TextRow.SMALL),
            resultRow(Rez.Strings.FirstDrops, _shot.getFirstDrops(),
                Settings.getFirstDropsMin(), Settings.getFirstDropsMax()),
            resultRow(Rez.Strings.Extraction, _shot.getExtraction(),
                Settings.getExtractionMin(), Settings.getExtractionMax()),
            resultRow(Rez.Strings.Total, total, min, max)
        ] as Array<TextRow>;
        var adviceRows = [] as Array<TextRow>;
        for (var i = 0; i < advice.size(); i++) {
            adviceRows.add(new TextRow(advice[i], Graphics.COLOR_WHITE, TextRow.MEDIUM));
        }
        if (RowStack.getWindow() != null) {
            // Next to the Instinct window there is room only for short rows, the times go
            // under it. "Last grind 12." has to be in two rows and the title has to go.
            var action = adviceRows[adviceRows.size() - 1];
            var head = [_resultRows[0], adviceRows[0]] as Array<TextRow>;
            if (adviceRows.size() > 2) {
                var lastGrind = advice[1];
                var split = lastGrind.length() - Settings.formatGrind(Settings.getGrind()).length() - 1;
                head = [
                    adviceRows[0],
                    new TextRow(lastGrind.substring(0, split - 1) as String, Graphics.COLOR_WHITE, TextRow.MEDIUM),
                    new TextRow(lastGrind.substring(split, lastGrind.length()) as String, Graphics.COLOR_WHITE, TextRow.MEDIUM)
                ] as Array<TextRow>;
            }
            _resultRows = head.addAll(_resultRows.slice(1, null)) as Array<TextRow>;
            adviceRows = [action] as Array<TextRow>;
        }
        _resultRows.addAll(adviceRows);
    }

    function onUpdate(dc as Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        RowStack.draw(dc, getRows());
    }

    // What the screen shows in the current state of the shot
    function getRows() as Array<TextRow> {
        switch (_shot.getState()) {
            case STATE_FIRST_DROPS:
                return timerRows(Rez.Strings.FirstDrops, _shot.getFirstDrops(),
                    Settings.getFirstDropsMin(), Settings.getFirstDropsMax());
            case STATE_EXTRACTION:
                return timerRows(Rez.Strings.Extraction, _shot.getExtraction(),
                    Settings.getExtractionMin(), Settings.getExtractionMax());
            case STATE_RESULTS:
                return _resultRows;
            default:
                return readyRows();
        }
    }

    private function readyRows() as Array<TextRow> {
        var recipe = new TextRow(Settings.getDose().toString() + " g", Graphics.COLOR_WHITE, TextRow.LARGE);
        recipe.setArrowTo(Settings.getYield().toString() + " g");

        var rows = [
            new TextRow(text(Rez.Strings.Ready), Graphics.COLOR_GREEN, TextRow.MEDIUM),
            recipe
        ] as Array<TextRow>;
        if (Settings.getGrind() > 0) {
            rows.add(new TextRow(text(Rez.Strings.Grind) + " " + Settings.formatGrind(Settings.getGrind()),
                Graphics.COLOR_WHITE, TextRow.MEDIUM));
        }
        rows.add(new TextRow(text(Rez.Strings.SettingsHint), Graphics.COLOR_LT_GRAY, TextRow.SMALL));
        return rows;
    }

    private function timerRows(title as ResourceId, seconds as Number, min as Number, max as Number) as Array<TextRow> {
        return [
            new TextRow(text(title), Graphics.COLOR_YELLOW, TextRow.MEDIUM),
            new TextRow(formatRange(min, max), Graphics.COLOR_WHITE, TextRow.SMALL),
            new TextRow(formatTime(seconds), rangeColor(seconds, min, max), TextRow.NUMBER),
            new TextRow(text(Rez.Strings.Total) + " " + formatTime(_shot.getTotal()),
                Graphics.COLOR_WHITE, TextRow.MEDIUM)
        ] as Array<TextRow>;
    }

    // The range is written next to the time, so the result is clear without colors
    private function resultRow(title as ResourceId, seconds as Number, min as Number, max as Number) as TextRow {
        return new TextRow(text(title) + " " + seconds.toString() + " s (" + min.toString() + "-" + max.toString() + ")",
            rangeColor(seconds, min, max), TextRow.SMALL);
    }

    private function rangeColor(seconds as Number, min as Number, max as Number) as ColorType {
        return min <= seconds && seconds <= max ? Graphics.COLOR_GREEN : Graphics.COLOR_PINK;
    }

    private function formatRange(min as Number, max as Number) as String {
        return min.toString() + "-" + max.toString() + " s";
    }

    private function formatTime(seconds as Number) as String {
        return (seconds / 60).toString() + ":" + (seconds % 60).format("%02d");
    }

    private function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }
}
