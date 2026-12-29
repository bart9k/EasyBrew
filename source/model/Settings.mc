import Toybox.Application;
import Toybox.Lang;

// Everything the user can set. Values are kept in the application storage,
// so they survive closing the app. Times are seconds, weights are grams, dose and
// grind are in tenths (185 = 18.5).
module Settings {
    const DEFAULT_FIRST_DROPS_MIN = 5;
    const DEFAULT_FIRST_DROPS_MAX = 10;
    const DEFAULT_EXTRACTION_MIN = 20;
    const DEFAULT_EXTRACTION_MAX = 25;
    const DEFAULT_DOUBLE_BASKET = 18;
    const DEFAULT_SINGLE_BASKET = 8;

    const DEFAULT_START_DELAY = 3;

    const DEFAULT_DOUBLE_YIELD = 36;
    const DEFAULT_SINGLE_YIELD = 20;

    // Limits of the settings
    const TIME_LOWEST = 1;
    const TIME_HIGHEST = 90;
    const START_DELAY_HIGHEST = 30;
    const DOSE_LOWEST = 10;
    const DOSE_HIGHEST = 400;
    const BASKET_LOWEST = 1;
    const BASKET_HIGHEST = 40;
    const YIELD_LOWEST = 1;
    const YIELD_HIGHEST = 150;

    // Reading the storage is slow and the values are needed on every redraw
    var _cache as Dictionary<String, Number> = {} as Dictionary<String, Number>;

    function getFirstDropsMin() as Number { return read("firstDropsMin", DEFAULT_FIRST_DROPS_MIN); }
    function getFirstDropsMax() as Number { return read("firstDropsMax", DEFAULT_FIRST_DROPS_MAX); }
    function getExtractionMin() as Number { return read("extractionMin", DEFAULT_EXTRACTION_MIN); }
    function getExtractionMax() as Number { return read("extractionMax", DEFAULT_EXTRACTION_MAX); }

    // Seconds between the button and the start of the measurement, 0 is off
    function getStartDelay() as Number { return read("startDelay", DEFAULT_START_DELAY); }

    function isVibrationOn() as Boolean { return read("vibration", 1) == 1; }

    // Each basket has its own dose and yield
    function getDose() as Number { return read(doseKey(isSingleBasket()), getBasket() * 10); }
    function getYield() as Number {
        var single = isSingleBasket();
        return read(yieldKey(single), single ? DEFAULT_SINGLE_YIELD : DEFAULT_DOUBLE_YIELD);
    }

    // Size of the basket in use. Both sizes are remembered.
    function isSingleBasket() as Boolean { return read("singleBasket", 0) == 1; }
    function getBasket() as Number { return getBasketSize(isSingleBasket()); }
    function getBasketSize(single as Boolean) as Number {
        return single ? read("singleBasketSize", DEFAULT_SINGLE_BASKET) : read("doubleBasketSize", DEFAULT_DOUBLE_BASKET);
    }

    // Grinder setting, 0 when the user has not set it
    function getGrind() as Number { return read("grind", 0); }

    // The range for the whole shot is always the sum of both phases
    function getTotalMin() as Number { return getFirstDropsMin() + getExtractionMin(); }
    function getTotalMax() as Number { return getFirstDropsMax() + getExtractionMax(); }

    function setFirstDropsMin(value as Number) as Void { write("firstDropsMin", value); }
    function setFirstDropsMax(value as Number) as Void { write("firstDropsMax", value); }
    function setExtractionMin(value as Number) as Void { write("extractionMin", value); }
    function setExtractionMax(value as Number) as Void { write("extractionMax", value); }
    function setDose(value as Number) as Void { write(doseKey(isSingleBasket()), value); }
    function setStartDelay(value as Number) as Void { write("startDelay", value); }
    function setVibration(on as Boolean) as Void { write("vibration", on ? 1 : 0); }
    function setYield(value as Number) as Void { write(yieldKey(isSingleBasket()), value); }
    function setGrind(value as Number) as Void { write("grind", value); }

    // Brings back the dose and the yield of this basket. A new size fills in the dose,
    // the yield is the amount in the cup and stays.
    function setBasket(single as Boolean, size as Number) as Void {
        write("singleBasket", single ? 1 : 0);
        if (size != getBasketSize(single)) {
            write(single ? "singleBasketSize" : "doubleBasketSize", size);
            setDose(size * 10);
        }
    }

    function doseKey(single as Boolean) as String { return single ? "singleDose" : "doubleDose"; }
    function yieldKey(single as Boolean) as String { return single ? "singleYield" : "doubleYield"; }

    // Older test versions had one dose and yield for both baskets, the very first one
    // in whole grams. They belong to the basket which was in use.
    function moveOldValues() as Void {
        var dose = read("doseTenths", read("dose", 0) * 10);
        var yield = read("yield", 0);
        if (dose > 0) {
            setDose(dose);
        }
        if (yield > 0) {
            setYield(yield);
        }
        if (dose > 0 || yield > 0) {
            remove("doseTenths");
            remove("dose");
            remove("yield");
        }
    }

    function resetTimes() as Void {
        remove("firstDropsMin");
        remove("firstDropsMax");
        remove("extractionMin");
        remove("extractionMax");
    }

    // 120 -> "12", 125 -> "12.5"
    function formatTenths(tenths as Number) as String {
        var text = (tenths / 10).toString();
        return tenths % 10 == 0 ? text : text + "." + (tenths % 10).toString();
    }

    function read(key as String, defaultValue as Number) as Number {
        var value = _cache[key];
        if (value == null) {
            var stored = Storage.getValue(key);
            value = stored instanceof Number ? stored : defaultValue;
            _cache[key] = value;
        }
        return value;
    }

    // Some defaults depend on other settings, so a change forgets everything
    function write(key as String, value as Number) as Void {
        Storage.setValue(key, value);
        forget();
    }

    function remove(key as String) as Void {
        Storage.deleteValue(key);
        forget();
    }

    function forget() as Void {
        _cache = {} as Dictionary<String, Number>;
    }
}
