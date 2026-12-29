import Toybox.Application;
import Toybox.Lang;

// Everything the user can set. Values are kept in the application storage,
// so they survive closing the app. Times are seconds, weights are grams.
module Settings {
    const DEFAULT_FIRST_DROPS_MIN = 5;
    const DEFAULT_FIRST_DROPS_MAX = 10;
    const DEFAULT_EXTRACTION_MIN = 20;
    const DEFAULT_EXTRACTION_MAX = 25;
    const DEFAULT_DOUBLE_BASKET = 18;
    const DEFAULT_SINGLE_BASKET = 8;

    // Yield offered for a new basket is this many times the dose
    const YIELD_RATIO = 2;

    // Limits offered by the pickers
    const TIME_LOWEST = 1;
    const TIME_HIGHEST = 90;
    const DOSE_LOWEST = 1;
    const DOSE_HIGHEST = 40;
    const YIELD_LOWEST = 1;
    const YIELD_HIGHEST = 150;

    function getFirstDropsMin() as Number { return read("firstDropsMin", DEFAULT_FIRST_DROPS_MIN); }
    function getFirstDropsMax() as Number { return read("firstDropsMax", DEFAULT_FIRST_DROPS_MAX); }
    function getExtractionMin() as Number { return read("extractionMin", DEFAULT_EXTRACTION_MIN); }
    function getExtractionMax() as Number { return read("extractionMax", DEFAULT_EXTRACTION_MAX); }
    function getDose() as Number { return read("dose", getBasket()); }
    function getYield() as Number { return read("yield", getBasket() * YIELD_RATIO); }

    // Size of the basket in use. Both sizes are remembered.
    function isSingleBasket() as Boolean { return read("singleBasket", 0) == 1; }
    function getBasket() as Number { return getBasketSize(isSingleBasket()); }
    function getBasketSize(single as Boolean) as Number {
        return single ? read("singleBasketSize", DEFAULT_SINGLE_BASKET) : read("doubleBasketSize", DEFAULT_DOUBLE_BASKET);
    }

    // Grinder setting in tenths (125 = 12.5), 0 when the user has not set it
    function getGrind() as Number { return read("grind", 0); }

    // The range for the whole shot is always the sum of both phases
    function getTotalMin() as Number { return getFirstDropsMin() + getExtractionMin(); }
    function getTotalMax() as Number { return getFirstDropsMax() + getExtractionMax(); }

    function setFirstDropsMin(value as Number) as Void { Storage.setValue("firstDropsMin", value); }
    function setFirstDropsMax(value as Number) as Void { Storage.setValue("firstDropsMax", value); }
    function setExtractionMin(value as Number) as Void { Storage.setValue("extractionMin", value); }
    function setExtractionMax(value as Number) as Void { Storage.setValue("extractionMax", value); }
    function setDose(value as Number) as Void { Storage.setValue("dose", value); }
    function setYield(value as Number) as Void { Storage.setValue("yield", value); }
    function setGrind(value as Number) as Void { Storage.setValue("grind", value); }

    // A changed basket fills in the dose and the yield: 18 -> 36 g, 8 -> 16 g
    function setBasket(single as Boolean, size as Number) as Void {
        if (single == isSingleBasket() && size == getBasket()) {
            return;
        }
        Storage.setValue("singleBasket", single ? 1 : 0);
        Storage.setValue(single ? "singleBasketSize" : "doubleBasketSize", size);
        setDose(size);
        setYield(size * YIELD_RATIO);
    }

    function resetTimes() as Void {
        Storage.deleteValue("firstDropsMin");
        Storage.deleteValue("firstDropsMax");
        Storage.deleteValue("extractionMin");
        Storage.deleteValue("extractionMax");
    }

    // Yield for a new dose in the same ratio as before, e.g. 18:36 and 16 g -> 32 g
    function scaleYield(newDose as Number, oldDose as Number, oldYield as Number) as Number {
        var scaled = (newDose * oldYield + oldDose / 2) / oldDose;
        if (scaled < YIELD_LOWEST) {
            return YIELD_LOWEST;
        }
        return scaled > YIELD_HIGHEST ? YIELD_HIGHEST : scaled;
    }

    // 120 -> "12", 125 -> "12.5"
    function formatGrind(tenths as Number) as String {
        var text = (tenths / 10).toString();
        return tenths % 10 == 0 ? text : text + "." + (tenths % 10).toString();
    }

    function read(key as String, defaultValue as Number) as Number {
        var value = Storage.getValue(key);
        return value instanceof Number ? value : defaultValue;
    }
}
