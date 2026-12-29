import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => Rez.Strings.Settings});
        var ids = [:dose, :yield, :grind, :basket, :firstDropsMin, :firstDropsMax,
            :extractionMin, :extractionMax, :resetTimes] as Array<Symbol>;
        for (var i = 0; i < ids.size(); i++) {
            addItem(new WatchUi.MenuItem("", null, ids[i], null));
        }
        refresh();
    }

    // Name and current value on one line, e.g. "Dose: 18 g"
    function refresh() as Void {
        var grind = Settings.getGrind();
        var basket = Settings.isSingleBasket() ? Rez.Strings.SingleBasket : Rez.Strings.DoubleBasket;
        setText(:dose, menuLabel(Rez.Strings.Dose, Settings.getDose() + " g"));
        setText(:yield, menuLabel(Rez.Strings.Yield, Settings.getYield() + " g"));
        setText(:grind, menuLabel(Rez.Strings.Grind,
            grind > 0 ? Settings.formatGrind(grind) : WatchUi.loadResource(Rez.Strings.NotSet) as String));
        setText(:basket, menuLabel(Rez.Strings.Basket,
            (WatchUi.loadResource(basket) as String) + " " + Settings.getBasket() + " g"));
        setText(:firstDropsMin, menuLabel(Rez.Strings.FirstDropsMin, Settings.getFirstDropsMin() + " s"));
        setText(:firstDropsMax, menuLabel(Rez.Strings.FirstDropsMax, Settings.getFirstDropsMax() + " s"));
        setText(:extractionMin, menuLabel(Rez.Strings.ExtractionMin, Settings.getExtractionMin() + " s"));
        setText(:extractionMax, menuLabel(Rez.Strings.ExtractionMax, Settings.getExtractionMax() + " s"));
        setText(:resetTimes, WatchUi.loadResource(Rez.Strings.ResetTimes) as String);
    }

    private function setText(id as Symbol, text as String) as Void {
        var item = getItem(findItemById(id));
        if (item != null) {
            item.setLabel(text);
        }
    }
}

function menuLabel(name as ResourceId, value as String) as String {
    return (WatchUi.loadResource(name) as String) + ": " + value;
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _menu as SettingsMenu;

    function initialize(menu as SettingsMenu) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    // The limits of the time screens keep the shortest time from getting over the longest
    function onSelect(item as MenuItem) as Void {
        switch (item.getId() as Symbol) {
            case :dose:
                open(new ValueInput(Rez.Strings.Dose, Settings.DOSE_LOWEST, Settings.DOSE_HIGHEST,
                    Settings.getDose(), " g"), method(:onDose));
                break;
            case :yield:
                open(yieldInput(Settings.getYield()), method(:onYield));
                break;
            case :grind:
                open(new GrindInput(Settings.getGrind()), method(:onGrind));
                break;
            case :basket:
                WatchUi.pushView(new BasketMenu(), new BasketMenuDelegate(_menu), WatchUi.SLIDE_LEFT);
                break;
            case :firstDropsMin:
                open(new ValueInput(Rez.Strings.FirstDropsMin, Settings.TIME_LOWEST, Settings.getFirstDropsMax(),
                    Settings.getFirstDropsMin(), " s"), method(:onFirstDropsMin));
                break;
            case :firstDropsMax:
                open(new ValueInput(Rez.Strings.FirstDropsMax, Settings.getFirstDropsMin(), Settings.TIME_HIGHEST,
                    Settings.getFirstDropsMax(), " s"), method(:onFirstDropsMax));
                break;
            case :extractionMin:
                open(new ValueInput(Rez.Strings.ExtractionMin, Settings.TIME_LOWEST, Settings.getExtractionMax(),
                    Settings.getExtractionMin(), " s"), method(:onExtractionMin));
                break;
            case :extractionMax:
                open(new ValueInput(Rez.Strings.ExtractionMax, Settings.getExtractionMin(), Settings.TIME_HIGHEST,
                    Settings.getExtractionMax(), " s"), method(:onExtractionMax));
                break;
            case :resetTimes:
                WatchUi.pushView(new WatchUi.Confirmation(WatchUi.loadResource(Rez.Strings.ResetTimesQuestion) as String),
                    new ResetTimesDelegate(_menu), WatchUi.SLIDE_LEFT);
                break;
        }
    }

    // A new dose offers the yield in the same ratio. Back keeps the old yield.
    function onDose(value as Number) as Void {
        var oldDose = Settings.getDose();
        Settings.setDose(value);
        if (value == oldDose) {
            close();
            return;
        }
        _menu.refresh();
        var input = yieldInput(Settings.scaleYield(value, oldDose, Settings.getYield()));
        WatchUi.switchToView(input, new ValueInputDelegate(input, method(:onYield)), WatchUi.SLIDE_LEFT);
    }

    function onYield(value as Number) as Void {
        Settings.setYield(value);
        close();
    }

    function onGrind(value as Number) as Void {
        Settings.setGrind(value);
        close();
    }

    function onFirstDropsMin(value as Number) as Void {
        Settings.setFirstDropsMin(value);
        close();
    }

    function onFirstDropsMax(value as Number) as Void {
        Settings.setFirstDropsMax(value);
        close();
    }

    function onExtractionMin(value as Number) as Void {
        Settings.setExtractionMin(value);
        close();
    }

    function onExtractionMax(value as Number) as Void {
        Settings.setExtractionMax(value);
        close();
    }

    private function yieldInput(current as Number) as ValueInput {
        return new ValueInput(Rez.Strings.Yield, Settings.YIELD_LOWEST, Settings.YIELD_HIGHEST, current, " g");
    }

    private function open(input as ValueInput, callback as ValueCallback) as Void {
        WatchUi.pushView(input, new ValueInputDelegate(input, callback), WatchUi.SLIDE_LEFT);
    }

    private function close() as Void {
        _menu.refresh();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Double or single basket, then its size in grams
class BasketMenu extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => Rez.Strings.Basket, :focus => Settings.isSingleBasket() ? 1 : 0});
        addItem(new WatchUi.MenuItem(menuLabel(Rez.Strings.DoubleBasket, Settings.getBasketSize(false) + " g"), null, :double, null));
        addItem(new WatchUi.MenuItem(menuLabel(Rez.Strings.SingleBasket, Settings.getBasketSize(true) + " g"), null, :single, null));
    }
}

class BasketMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _menu as SettingsMenu;
    private var _single as Boolean = false;

    function initialize(menu as SettingsMenu) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    function onSelect(item as MenuItem) as Void {
        _single = item.getId() == :single;
        var input = new ValueInput(_single ? Rez.Strings.SingleBasket : Rez.Strings.DoubleBasket,
            Settings.DOSE_LOWEST, Settings.DOSE_HIGHEST, Settings.getBasketSize(_single), " g");
        WatchUi.pushView(input, new ValueInputDelegate(input, method(:onSize)), WatchUi.SLIDE_LEFT);
    }

    // Closes the number and the basket menu
    function onSize(value as Number) as Void {
        Settings.setBasket(_single, value);
        _menu.refresh();
        WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

class ResetTimesDelegate extends WatchUi.ConfirmationDelegate {
    private var _menu as SettingsMenu;

    function initialize(menu as SettingsMenu) {
        ConfirmationDelegate.initialize();
        _menu = menu;
    }

    function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            Settings.resetTimes();
            _menu.refresh();
        }
        return true;
    }
}
