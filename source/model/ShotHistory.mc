import Toybox.Application;
import Toybox.Lang;
import Toybox.Time;

// Finished shot with everything needed to show it later: the ranges and the recipe
// may be different by then. Times are seconds, dose and grind are tenths.
class ShotRecord {
    var time as Number;
    var firstDrops as Number;
    var firstDropsMin as Number;
    var firstDropsMax as Number;
    var extraction as Number;
    var extractionMin as Number;
    var extractionMax as Number;
    var dose as Number;
    var basket as Number;
    var grind as Number;

    function initialize(values as Array<Number>) {
        time = values[0];
        firstDrops = values[1];
        firstDropsMin = values[2];
        firstDropsMax = values[3];
        extraction = values[4];
        extractionMin = values[5];
        extractionMax = values[6];
        dose = values[7];
        basket = values[8];
        grind = values[9];
    }

    function getTotal() as Number { return firstDrops + extraction; }
    function getTotalMin() as Number { return firstDropsMin + extractionMin; }
    function getTotalMax() as Number { return firstDropsMax + extractionMax; }

    function getAdvice() as Advice.Kind {
        return Advice.decide(getTotal(), getTotalMin(), getTotalMax(), dose, basket);
    }
}

// The last shots, the newest first. They survive closing the app.
module ShotHistory {
    const SIZE = 3;
    const KEY = "shots";

    // Saves a finished shot together with the current settings
    function add(shot as Shot) as ShotRecord {
        var values = [
            Time.now().value(),
            shot.getFirstDrops(), Settings.getFirstDropsMin(), Settings.getFirstDropsMax(),
            shot.getExtraction(), Settings.getExtractionMin(), Settings.getExtractionMax(),
            Settings.getDose(), Settings.getBasket(), Settings.getGrind()
        ] as Array<Number>;
        var shots = [values] as Array<Array<Number> >;
        shots.addAll(load().slice(0, SIZE - 1));
        Storage.setValue(KEY, shots as Application.Storage.ValueType);
        return new ShotRecord(values);
    }

    function getAll() as Array<ShotRecord> {
        var shots = load();
        var records = [] as Array<ShotRecord>;
        for (var i = 0; i < shots.size(); i++) {
            records.add(new ShotRecord(shots[i]));
        }
        return records;
    }

    function load() as Array<Array<Number> > {
        var shots = Storage.getValue(KEY);
        return shots instanceof Array ? shots as Array<Array<Number> > : [] as Array<Array<Number> >;
    }
}
