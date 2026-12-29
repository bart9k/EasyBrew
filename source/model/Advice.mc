import Toybox.Lang;
import Toybox.WatchUi;

// What to change for the next shot. Only one thing at a time: first the dose,
// if it does not fit the basket, and only then the grind.
module Advice {
    enum Kind {
        GOOD,
        FAST_DOSE,
        FAST_GRIND,
        SLOW_DOSE,
        SLOW_GRIND
    }

    // The dose fits when it is at most this many grams from the basket size.
    // Two grams would be a quarter of the dose in a single basket.
    function getTolerance(basket as Number) as Number {
        return basket <= 12 ? 1 : 2;
    }

    function decide(total as Number, totalMin as Number, totalMax as Number,
                    dose as Number, basket as Number) as Kind {
        if (total < totalMin) {
            return basket - dose > getTolerance(basket) ? FAST_DOSE : FAST_GRIND;
        }
        if (total > totalMax) {
            return dose - basket > getTolerance(basket) ? SLOW_DOSE : SLOW_GRIND;
        }
        return GOOD;
    }

    // Lines to show, grind is in tenths and 0 means not set
    function getLines(kind as Kind, dose as Number, basket as Number, grind as Number) as Array<String> {
        if (kind == GOOD) {
            return [text(Rez.Strings.GoodTime), text(Rez.Strings.ChangeNothing)] as Array<String>;
        }

        var fast = kind == FAST_DOSE || kind == FAST_GRIND;
        var lines = [text(fast ? Rez.Strings.TooFast : Rez.Strings.TooSlow)] as Array<String>;

        if (kind == FAST_DOSE || kind == SLOW_DOSE) {
            lines.add(Lang.format(text(Rez.Strings.UseDose), [basket, dose]));
        } else if (grind > 0) {
            lines.add(Lang.format(text(Rez.Strings.LastGrind), [Settings.formatGrind(grind)]));
            lines.add(text(fast ? Rez.Strings.GoFiner : Rez.Strings.GoCoarser));
        } else {
            lines.add(text(fast ? Rez.Strings.GrindFiner : Rez.Strings.GrindCoarser));
        }
        return lines;
    }

    function text(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }
}
