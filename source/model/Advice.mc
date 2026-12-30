import Toybox.Lang;

// What to change for the next shot. Only one thing at a time: first the dose,
// if it does not fit the basket, and only then the grind. Dose and grind are in tenths,
// the basket is in grams.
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
            return basket * 10 - dose > getTolerance(basket) * 10 ? FAST_DOSE : FAST_GRIND;
        }
        if (total > totalMax) {
            return dose - basket * 10 > getTolerance(basket) * 10 ? SLOW_DOSE : SLOW_GRIND;
        }
        return GOOD;
    }

    // Lines to show, grind 0 means not set
    function getLines(kind as Kind, dose as Number, basket as Number, grind as Number) as Array<String> {
        if (kind == GOOD) {
            return [getVerdict(kind), Texts.get(Rez.Strings.Enjoy)] as Array<String>;
        }

        var fast = kind == FAST_DOSE || kind == FAST_GRIND;
        var lines = [getVerdict(kind)] as Array<String>;

        if (kind == FAST_DOSE || kind == SLOW_DOSE) {
            lines.add(Lang.format(Texts.get(Rez.Strings.UseDose), [basket, Settings.formatTenths(dose)]));
        } else if (grind > 0) {
            lines.add(Lang.format(Texts.get(Rez.Strings.LastGrind), [Settings.formatTenths(grind)]));
            lines.add(Texts.get(fast ? Rez.Strings.GoFiner : Rez.Strings.GoCoarser));
        } else {
            lines.add(Texts.get(fast ? Rez.Strings.GrindFiner : Rez.Strings.GrindCoarser));
        }
        return lines;
    }

    function getVerdict(kind as Kind) as String {
        if (kind == GOOD) {
            return Texts.get(Rez.Strings.GreatTiming);
        }
        return Texts.get(kind == FAST_DOSE || kind == FAST_GRIND ? Rez.Strings.TooFast : Rez.Strings.TooSlow);
    }
}
