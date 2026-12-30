import Toybox.Lang;
import Toybox.WatchUi;

class SettingsMenu extends CompactMenu {

    function initialize() {
        CompactMenu.initialize(Rez.Strings.Settings, 0);
        addGroup([:dose, :yield, :yieldUnit, :grind, :basket] as Array<Symbol>, false);
        addGroup([:firstDropsMin, :firstDropsMax, :extractionMin, :extractionMax, :resetTimes] as Array<Symbol>, true);
        addGroup([:startDelay, :vibration] as Array<Symbol>, true);
        refresh();
    }

    private function addGroup(ids as Array<Symbol>, line as Boolean) as Void {
        for (var i = 0; i < ids.size(); i++) {
            addItem(new CompactMenuItem(ids[i], "", line && i == 0));
        }
    }

    // Name and current value on one line, e.g. "Dose: 18 g"
    function refresh() as Void {
        var grind = Settings.getGrind();
        setText(:dose, menuLabel(Rez.Strings.Dose, Settings.formatTenths(Settings.getDose()) + " g"));
        setText(:yield, menuLabel(Rez.Strings.Yield, Settings.getYield() + " " + Settings.getYieldUnit()));
        setText(:yieldUnit, menuLabel(Rez.Strings.YieldUnit, Settings.getYieldUnit()));
        setText(:grind, menuLabel(Rez.Strings.Grind,
            grind > 0 ? Settings.formatTenths(grind) : Texts.get(Rez.Strings.NotSet)));
        setText(:basket, menuLabel(Rez.Strings.Basket, Settings.getBasket() + " g"));
        setText(:firstDropsMin, menuLabel(Rez.Strings.DropsMinItem, Settings.getFirstDropsMin() + " s"));
        setText(:firstDropsMax, menuLabel(Rez.Strings.DropsMaxItem, Settings.getFirstDropsMax() + " s"));
        setText(:extractionMin, menuLabel(Rez.Strings.ExtractMinItem, Settings.getExtractionMin() + " s"));
        setText(:extractionMax, menuLabel(Rez.Strings.ExtractMaxItem, Settings.getExtractionMax() + " s"));
        var delay = Settings.getStartDelay();
        setText(:startDelay, menuLabel(Rez.Strings.StartDelay, delay > 0 ? delay + " s" : Texts.get(Rez.Strings.Off)));
        setText(:vibration, menuLabel(Rez.Strings.Vibration,
            Texts.get(Settings.isVibrationOn() ? Rez.Strings.On : Rez.Strings.Off)));
        setText(:resetTimes, Texts.get(Rez.Strings.ResetTimes));
    }

    private function setText(id as Symbol, text as String) as Void {
        var item = getItem(findItemById(id));
        if (item instanceof CompactMenuItem) {
            item.setText(text);
        }
    }
}

function menuLabel(name as ResourceId, value as String) as String {
    return Texts.get(name) + ": " + value;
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
                open(new TenthsInput(Rez.Strings.Dose, Settings.DOSE_LOWEST, Settings.DOSE_HIGHEST,
                    Settings.getDose(), " g"), method(:onDose));
                break;
            case :yield:
                open(new ValueInput(Rez.Strings.Yield, Settings.YIELD_LOWEST, Settings.getYieldHighest(),
                    Settings.getYield(), " " + Settings.getYieldUnit()), method(:onYield));
                break;
            case :yieldUnit:
                Settings.setYieldInMl(!Settings.isYieldInMl());
                _menu.refresh();
                WatchUi.requestUpdate();
                break;
            case :grind:
                open(new TenthsInput(Rez.Strings.GrindTitle, 0, 999, Settings.getGrind(), ""), method(:onGrind));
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
            case :startDelay:
                open(new DelayInput(Settings.getStartDelay()), method(:onStartDelay));
                break;
            case :vibration:
                Settings.setVibration(!Settings.isVibrationOn());
                _menu.refresh();
                WatchUi.requestUpdate();
                break;
            case :resetTimes:
                WatchUi.pushView(new WatchUi.Confirmation(Texts.get(Rez.Strings.ResetTimesQuestion)),
                    new ResetTimesDelegate(_menu), WatchUi.SLIDE_LEFT);
                break;
        }
    }

    function onDose(value as Number) as Void {
        Settings.setDose(value);
        close();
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

    function onStartDelay(value as Number) as Void {
        Settings.setStartDelay(value);
        close();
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
class BasketMenu extends CompactMenu {

    function initialize() {
        CompactMenu.initialize(Rez.Strings.Basket, Settings.isSingleBasket() ? 1 : 0);
        addItem(new CompactMenuItem(:double, menuLabel(Rez.Strings.DoubleBasket, Settings.getBasketSize(false) + " g"), false));
        addItem(new CompactMenuItem(:single, menuLabel(Rez.Strings.SingleBasket, Settings.getBasketSize(true) + " g"), false));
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
            Settings.BASKET_LOWEST, Settings.BASKET_HIGHEST, Settings.getBasketSize(_single), " g");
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
