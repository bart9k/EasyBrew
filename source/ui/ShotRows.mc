import Toybox.Graphics;
import Toybox.Lang;

// A finished shot on the screen: title, times and lines about it
module ShotRows {
    function build(title as String, shot as ShotRecord, lines as Array<String>) as Array<TextRow> {
        var titleRow = new TextRow(title, Graphics.COLOR_YELLOW, TextRow.SMALL);
        var times = [
            timeRow(Rez.Strings.FirstDrops, shot.firstDrops, shot.firstDropsMin, shot.firstDropsMax),
            timeRow(Rez.Strings.Extraction, shot.extraction, shot.extractionMin, shot.extractionMax),
            timeRow(Rez.Strings.Total, shot.getTotal(), shot.getTotalMin(), shot.getTotalMax())
        ] as Array<TextRow>;

        var rows = [titleRow] as Array<TextRow>;
        if (RowStack.getWindow() == null) {
            rows.addAll(times);
            for (var i = 0; i < lines.size(); i++) {
                rows.add(lineRow(lines[i]));
            }
            return rows;
        }

        // Next to the Instinct window there is room only for short rows, the times go under it
        rows.add(lineRow(lines[0]));
        rows.addAll(times);
        rows.add(lineRow(lines[lines.size() - 1]));
        return rows;
    }

    // Results with the advice. Long advice does not fit next to the Instinct window or
    // under it, there it is in two short rows instead of the title.
    function buildResults(shot as ShotRecord) as Array<TextRow> {
        var kind = shot.getAdvice();
        var lines = Advice.getLines(kind, shot.dose, shot.basket, shot.grind);
        var rows = build(Texts.get(Rez.Strings.Results), shot, lines);
        if (RowStack.getWindow() == null) {
            return rows;
        }

        var times = rows.slice(2, 5) as Array<TextRow>;
        var head = [lineRow(lines[0])] as Array<TextRow>;
        if (lines.size() > 2) {
            // "Last grind" and "12.", what to do is under the times
            head.addAll(splitRow(lines[1], lines[1].length() - Settings.formatTenths(shot.grind).length() - 1));
            times.add(lineRow(lines[2]));
        } else if (kind == Advice.FAST_DOSE || kind == Advice.SLOW_DOSE) {
            // "Use 18 g," and "not 16.5 g."
            var comma = lines[1].find(", ");
            head.addAll(splitRow(lines[1], comma == null ? lines[1].length() : comma + 2));
        } else {
            return rows;
        }
        return head.addAll(times) as Array<TextRow>;
    }

    // Two rows, the second one starts at this position
    function splitRow(text as String, position as Number) as Array<TextRow> {
        return [
            lineRow(text.substring(0, position - 1) as String),
            lineRow(text.substring(position, text.length()) as String)
        ] as Array<TextRow>;
    }

    function rangeColor(seconds as Number, min as Number, max as Number) as ColorType {
        return min <= seconds && seconds <= max ? Graphics.COLOR_GREEN : Graphics.COLOR_PINK;
    }

    // The range is written next to the time, so the result is clear without colors
    function timeRow(title as ResourceId, seconds as Number, min as Number, max as Number) as TextRow {
        return new TextRow(Texts.get(title) + " " + seconds + " s (" + min + "-" + max + ")",
            rangeColor(seconds, min, max), TextRow.SMALL);
    }

    function lineRow(text as String) as TextRow {
        return new TextRow(text, Graphics.COLOR_WHITE, TextRow.MEDIUM);
    }
}
