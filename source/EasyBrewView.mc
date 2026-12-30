import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class EasyBrewView extends WatchUi.View {
    private var _shot as Shot;
    private var _resultRows as Array<TextRow> = [] as Array<TextRow>;

    // Finding the fonts and the places for the rows takes the most time of the drawing.
    // It is done once for each screen, not every second.
    private var _layout as Array<RowPlace>?;
    private var _layoutKey as String = "";

    function initialize(shot as Shot) {
        View.initialize();
        _shot = shot;
    }

    // Results belong to the finished shot. They are built once, so changing the
    // dose or the grind for the next shot does not rewrite them.
    function showResults(shot as ShotRecord) as Void {
        _resultRows = ShotRows.buildResults(shot);
    }

    function onUpdate(dc as Dc) as Void {
        // The whole screen lights up when the countdown ends, it has to be clear
        // also with the vibration off
        var flash = _shot.isCountdownOver();
        var background = RowStack.isInstinct() ? Graphics.COLOR_WHITE : Graphics.COLOR_GREEN;
        dc.setColor(Graphics.COLOR_WHITE, flash ? background : Graphics.COLOR_BLACK);
        dc.clear();

        var rows = getRows();
        // "54 ml" is as long as "100 g", but wider
        var key = _shot.getState() + Settings.getYieldUnit();
        for (var i = 0; i < rows.size(); i++) {
            key += "," + rows[i].getLength();
        }
        var layout = _layout;
        if (layout == null || !key.equals(_layoutKey)) {
            layout = RowStack.findLayout(dc, rows);
            _layout = layout;
            _layoutKey = key;
        }
        RowStack.drawLayout(dc, rows, layout, flash ? Graphics.COLOR_BLACK : null);
    }

    // What the screen shows in the current state of the shot
    function getRows() as Array<TextRow> {
        switch (_shot.getState()) {
            case STATE_COUNTDOWN:
                return [
                    new TextRow(Texts.get(Rez.Strings.MachineOn), Graphics.COLOR_YELLOW, TextRow.MEDIUM),
                    new TextRow(_shot.getCountdown().toString(), Graphics.COLOR_WHITE, TextRow.NUMBER),
                    new TextRow(Texts.get(Rez.Strings.CancelHint), Graphics.COLOR_LT_GRAY, TextRow.SMALL)
                ] as Array<TextRow>;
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
        var recipe = new TextRow(Settings.formatTenths(Settings.getDose()) + " g", Graphics.COLOR_WHITE, TextRow.LARGE);
        recipe.setArrowTo(Settings.getYield() + " " + Settings.getYieldUnit());

        var rows = [
            new TextRow(Texts.get(Rez.Strings.Ready), Graphics.COLOR_GREEN, TextRow.MEDIUM),
            recipe
        ] as Array<TextRow>;
        if (Settings.getGrind() > 0) {
            rows.add(new TextRow(Texts.get(Rez.Strings.Grind) + " " + Settings.formatTenths(Settings.getGrind()),
                Graphics.COLOR_WHITE, TextRow.MEDIUM));
        }
        // Watches without these buttons use swipes, which go the other way
        var buttons = (System.getDeviceSettings().inputButtons & System.BUTTON_INPUT_UP) != 0;
        rows.add(new TextRow(Texts.get(buttons ? Rez.Strings.HistoryButton : Rez.Strings.HistorySwipe),
            Graphics.COLOR_LT_GRAY, TextRow.SMALL));
        rows.add(new TextRow(Texts.get(buttons ? Rez.Strings.SettingsButton : Rez.Strings.SettingsSwipe),
            Graphics.COLOR_LT_GRAY, TextRow.SMALL));
        return rows;
    }

    private function timerRows(title as ResourceId, seconds as Number, min as Number, max as Number) as Array<TextRow> {
        return [
            new TextRow(Texts.get(title), Graphics.COLOR_YELLOW, TextRow.MEDIUM),
            new TextRow(min + "-" + max + " s", Graphics.COLOR_WHITE, TextRow.SMALL),
            new TextRow(formatTime(seconds), ShotRows.rangeColor(seconds, min, max), TextRow.NUMBER),
            new TextRow(Texts.get(Rez.Strings.Total) + " " + formatTime(_shot.getTotal()),
                Graphics.COLOR_WHITE, TextRow.MEDIUM)
        ] as Array<TextRow>;
    }

    private function formatTime(seconds as Number) as String {
        return (seconds / 60) + ":" + (seconds % 60).format("%02d");
    }
}
