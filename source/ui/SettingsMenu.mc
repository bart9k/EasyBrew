import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends WatchUi.Menu2 {

    function initialize() {
        Menu2.initialize({:title => Rez.Strings.Settings});
        add(Rez.Strings.Dose, :dose);
        add(Rez.Strings.Yield, :yield);
        add(Rez.Strings.Grind, :grind);
        add(Rez.Strings.Basket, :basket);
        add(Rez.Strings.FirstDropsMin, :firstDropsMin);
        add(Rez.Strings.FirstDropsMax, :firstDropsMax);
        add(Rez.Strings.ExtractionMin, :extractionMin);
        add(Rez.Strings.ExtractionMax, :extractionMax);
        add(Rez.Strings.ResetTimes, :resetTimes);
        refresh();
    }

    private function add(label as ResourceId, id as Symbol) as Void {
        addItem(new WatchUi.MenuItem(label, null, id, null));
    }

    // Writes the current values under the item names
    function refresh() as Void {
        var grind = Settings.getGrind();
        setValue(:dose, Settings.getDose() + " g");
        setValue(:yield, Settings.getYield() + " g");
        setValue(:grind, grind > 0 ? Settings.formatGrind(grind) : WatchUi.loadResource(Rez.Strings.NotSet) as String);
        setValue(:basket, (WatchUi.loadResource(Settings.isSingleBasket() ? Rez.Strings.SingleBasket : Rez.Strings.DoubleBasket) as String)
            + " " + Settings.getBasket() + " g");
        setValue(:firstDropsMin, Settings.getFirstDropsMin() + " s");
        setValue(:firstDropsMax, Settings.getFirstDropsMax() + " s");
        setValue(:extractionMin, Settings.getExtractionMin() + " s");
        setValue(:extractionMax, Settings.getExtractionMax() + " s");
        setValue(:resetTimes, Settings.DEFAULT_FIRST_DROPS_MIN + "-" + Settings.DEFAULT_FIRST_DROPS_MAX + " s, "
            + Settings.DEFAULT_EXTRACTION_MIN + "-" + Settings.DEFAULT_EXTRACTION_MAX + " s");
    }

    private function setValue(id as Symbol, value as String) as Void {
        var item = getItem(findItemById(id));
        if (item != null) {
            item.setSubLabel(value);
        }
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _menu as SettingsMenu;

    function initialize(menu as SettingsMenu) {
        Menu2InputDelegate.initialize();
        _menu = menu;
    }

    // The limits of the time pickers keep the shortest time from getting over the longest
    function onSelect(item as MenuItem) as Void {
        switch (item.getId() as Symbol) {
            case :dose:
                open(numberPicker(Rez.Strings.Dose, Settings.DOSE_LOWEST, Settings.DOSE_HIGHEST,
                    Settings.getDose(), " g"), method(:onDose));
                break;
            case :yield:
                open(yieldPicker(Settings.getYield()), method(:onYield));
                break;
            case :grind:
                open(grindPicker(Settings.getGrind()), method(:onGrind));
                break;
            case :basket:
                WatchUi.pushView(new BasketMenu(), new BasketMenuDelegate(_menu), WatchUi.SLIDE_LEFT);
                break;
            case :firstDropsMin:
                open(numberPicker(Rez.Strings.FirstDropsMin, Settings.TIME_LOWEST, Settings.getFirstDropsMax(),
                    Settings.getFirstDropsMin(), " s"), method(:onFirstDropsMin));
                break;
            case :firstDropsMax:
                open(numberPicker(Rez.Strings.FirstDropsMax, Settings.getFirstDropsMin(), Settings.TIME_HIGHEST,
                    Settings.getFirstDropsMax(), " s"), method(:onFirstDropsMax));
                break;
            case :extractionMin:
                open(numberPicker(Rez.Strings.ExtractionMin, Settings.TIME_LOWEST, Settings.getExtractionMax(),
                    Settings.getExtractionMin(), " s"), method(:onExtractionMin));
                break;
            case :extractionMax:
                open(numberPicker(Rez.Strings.ExtractionMax, Settings.getExtractionMin(), Settings.TIME_HIGHEST,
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
        WatchUi.switchToView(yieldPicker(Settings.scaleYield(value, oldDose, Settings.getYield())),
            new ValuePickerDelegate(method(:onYield)), WatchUi.SLIDE_LEFT);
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

    private function yieldPicker(current as Number) as ValuePicker {
        return numberPicker(Rez.Strings.Yield, Settings.YIELD_LOWEST, Settings.YIELD_HIGHEST, current, " g");
    }

    private function open(picker as ValuePicker, callback as ValueCallback) as Void {
        WatchUi.pushView(picker, new ValuePickerDelegate(callback), WatchUi.SLIDE_LEFT);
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
        addItem(new WatchUi.MenuItem(Rez.Strings.DoubleBasket, Settings.getBasketSize(false) + " g", :double, null));
        addItem(new WatchUi.MenuItem(Rez.Strings.SingleBasket, Settings.getBasketSize(true) + " g", :single, null));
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
        var picker = numberPicker(_single ? Rez.Strings.SingleBasket : Rez.Strings.DoubleBasket,
            Settings.DOSE_LOWEST, Settings.DOSE_HIGHEST, Settings.getBasketSize(_single), " g");
        WatchUi.pushView(picker, new ValuePickerDelegate(method(:onSize)), WatchUi.SLIDE_LEFT);
    }

    // Closes the picker and the basket menu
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
