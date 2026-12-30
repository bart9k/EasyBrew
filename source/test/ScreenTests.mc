import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;
import Toybox.WatchUi;

// Screen tests, run them in the simulator for each type of display

// Off-screen bitmap of the display size. Not type checked, older and newer watches
// create it in a different way.
(:debug, :typecheck(false))
function createScreen() as Dc {
    var settings = System.getDeviceSettings();
    var options = {:width => settings.screenWidth, :height => settings.screenHeight};
    if (Graphics has :createBufferedBitmap) {
        return Graphics.createBufferedBitmap(options).get().getDc();
    }
    return (new Graphics.BufferedBitmap(options)).getDc();
}

(:debug)
function clearAll() as Void {
    Storage.clearValues();
    Settings.forget();
}

(:debug)
function checkScreen(logger as Logger, name as String, view as EasyBrewView) as Void {
    var dc = createScreen();
    view.onUpdate(dc);
    checkRows(logger, name, dc, view.getRows());
}

(:debug)
function checkRows(logger as Logger, name as String, dc as Dc, rows as Array<TextRow>) as Void {
    var steps = RowStack.findSteps(dc, rows);
    var texts = "";
    for (var i = 0; i < rows.size(); i++) {
        texts += " | " + rows[i].text;
    }
    logger.debug(name + " step " + steps + " top " + RowStack.findTop(dc, rows, steps) + texts);
    Test.assertMessage(RowStack.findTop(dc, rows, steps) != null, name + " does not fit");
}

// A whole shot through the button, with the longest texts
(:test)
function screensFit(logger as Logger) as Boolean {
    clearAll();
    var shot = new Shot();
    var view = new EasyBrewView(shot);
    checkScreen(logger, "ready", view);

    Settings.setBasket(false, 28);
    Settings.setYield(100);
    Settings.setGrind(888);
    Settings.setFirstDropsMin(20);
    Settings.setFirstDropsMax(30);
    Settings.setExtractionMin(40);
    Settings.setExtractionMax(50);
    checkScreen(logger, "ready long", view);
    Settings.setDose(285);
    Settings.setYieldInMl(true);
    Settings.setYield(Settings.YIELD_HIGHEST_ML);
    checkScreen(logger, "ready ml", view);
    Settings.setDose(280);

    shot.start(0, 30);
    checkScreen(logger, "countdown", view);
    shot.start(0, 0);
    shot.tick(28000);
    checkScreen(logger, "first drops", view);
    shot.press(28000);
    shot.tick(128000);
    checkScreen(logger, "extraction", view);
    shot.press(128000);
    view.showResults(ShotHistory.add(shot));
    checkScreen(logger, "results grind", view);
    checkRows(logger, "history", createScreen(), new HistoryView().getRows());

    Settings.setBasket(false, 18);
    Settings.setDose(285);
    view.showResults(ShotHistory.add(shot));
    checkScreen(logger, "results dose", view);
    checkRows(logger, "history dose", createScreen(), new HistoryView().getRows());
    clearAll();
    checkRows(logger, "history empty", createScreen(), new HistoryView().getRows());
    return true;
}

(:test)
function numberInput(logger as Logger) as Boolean {
    var input = new ValueInput(Rez.Strings.ExtractionMax, 5, 7, 6, " s");
    var dc = createScreen();
    input.onUpdate(dc);
    checkRows(logger, "number", dc, input.getRows());
    input.move(1);
    input.move(1);
    Test.assertEqual(7, input.getValue());
    input.move(-1);
    input.move(-1);
    input.move(-1);
    Test.assertEqual(5, input.getValue());
    Test.assert(!input.next());

    var grind = new TenthsInput(Rez.Strings.GrindTitle, 0, 999, 120, "");
    grind.onUpdate(dc);
    checkRows(logger, "grind", dc, grind.getRows());
    grind.move(1);
    Test.assert(grind.next());
    grind.move(1);
    Test.assertEqual(131, grind.getValue());
    Test.assert(!grind.next());
    Test.assert(grind.previous());
    grind.move(-1);
    Test.assertEqual(121, grind.getValue());

    // The marked part is the one which changes
    var dose = new TenthsInput(Rez.Strings.Dose, 10, 400, 185, " g");
    Test.assertEqual("18.5 g", dose.format(185));
    Test.assertEqual(0, dose.getMark("18.5 g")[0]);
    Test.assertEqual(2, dose.getMark("18.5 g")[1]);
    dose.next();
    Test.assertEqual(3, dose.getMark("18.5 g")[0]);
    Test.assertEqual(4, dose.getMark("18.5 g")[1]);
    dose.onUpdate(dc);
    checkRows(logger, "dose", dc, dose.getRows());

    var yield = new ValueInput(Rez.Strings.Yield, 1, 225, 225, " ml");
    yield.onUpdate(dc);
    checkRows(logger, "yield", dc, yield.getRows());
    Test.assertEqual(3, yield.getMark("225 ml")[1]);

    var delay = new DelayInput(1);
    delay.onUpdate(dc);
    checkRows(logger, "delay", dc, delay.getRows());
    delay.move(-1);
    Test.assertEqual("Off", delay.format(delay.getValue()));
    delay.onUpdate(dc);
    return true;
}

(:test)
function settingsAreKeptAndReset(logger as Logger) as Boolean {
    clearAll();
    Test.assertEqual(25, Settings.getTotalMin());
    Test.assertEqual(35, Settings.getTotalMax());

    var menu = new SettingsMenu();
    var delegate = new SettingsMenuDelegate(menu);
    delegate.onFirstDropsMax(15);
    // The amount in the cup stays when the dose changes
    delegate.onDose(200);
    Test.assertEqual(200, Settings.getDose());
    Test.assertEqual(36, Settings.getYield());
    delegate.onYield(40);
    delegate.onGrind(125);
    Test.assertEqual(40, Settings.getTotalMax());
    Test.assertEqual(40, Settings.getYield());
    Test.assertEqual(125, Settings.getGrind());

    Settings.resetTimes();
    Test.assertEqual(35, Settings.getTotalMax());
    Test.assertEqual(40, Settings.getYield());
    clearAll();
    return true;
}

(:test)
function basketsHaveOwnDoseAndYield(logger as Logger) as Boolean {
    clearAll();
    Test.assertEqual(180, Settings.getDose());
    Test.assertEqual(36, Settings.getYield());
    Settings.setDose(175);
    Settings.setYield(38);

    Settings.setBasket(true, 8);
    Test.assertEqual(8, Settings.getBasket());
    Test.assertEqual(80, Settings.getDose());
    Test.assertEqual(20, Settings.getYield());
    Settings.setDose(75);
    Settings.setYield(22);

    // Back to the other one and again to this one
    Settings.setBasket(false, 18);
    Test.assertEqual(175, Settings.getDose());
    Test.assertEqual(38, Settings.getYield());
    Settings.setBasket(true, 8);
    Test.assertEqual(75, Settings.getDose());
    Test.assertEqual(22, Settings.getYield());

    // A new size changes the dose, not the amount in the cup
    Settings.setBasket(false, 20);
    Test.assertEqual(200, Settings.getDose());
    Test.assertEqual(38, Settings.getYield());
    Test.assertEqual(8, Settings.getBasketSize(true));
    clearAll();
    return true;
}

(:test)
function yieldUnitDoesNotShiftTheValue(logger as Logger) as Boolean {
    clearAll();
    var menu = new SettingsMenu();
    var delegate = new SettingsMenuDelegate(menu);
    var unit = menu.getItem(menu.findItemById(:yieldUnit)) as CompactMenuItem;
    var yield = menu.getItem(menu.findItemById(:yield)) as CompactMenuItem;
    Test.assertEqual("Yield unit: g", unit.getText());
    delegate.onSelect(unit);
    Test.assertEqual("Yield unit: ml", unit.getText());
    Test.assertEqual("Yield: 54 ml", yield.getText());
    Settings.setBasket(true, 8);
    Test.assertEqual(30, Settings.getYield());
    Settings.setBasket(false, 18);

    // Every number comes back, also after confirming it unchanged in the other unit
    for (var value = 1; value <= Settings.YIELD_HIGHEST_ML; value++) {
        Settings.setYieldInMl(true);
        Settings.setYield(value);
        Settings.setYieldInMl(false);
        var grams = Settings.getYield();
        Test.assert(grams >= Settings.YIELD_LOWEST && grams <= Settings.YIELD_HIGHEST);
        Settings.setYield(grams);
        Settings.setYieldInMl(true);
        Test.assertEqual(value, Settings.getYield());
    }
    Settings.setYieldInMl(false);
    Settings.setYield(37);
    Settings.setYieldInMl(true);
    Test.assertEqual(56, Settings.getYield());
    Settings.setYieldInMl(false);
    Test.assertEqual(37, Settings.getYield());
    Test.assertEqual(225, Settings.toMl(Settings.YIELD_HIGHEST));

    // The dose stays in grams and is not touched
    Test.assertEqual(180, Settings.getDose());
    clearAll();
    return true;
}

// Values saved by the older test versions stay with the basket in use
(:test)
function oldValuesAreKept(logger as Logger) as Boolean {
    clearAll();
    Storage.setValue("dose", 17);
    Settings.moveOldValues();
    Test.assertEqual(170, Settings.getDose());
    Test.assertEqual(36, Settings.getYield());

    clearAll();
    Storage.setValue("singleBasket", 1);
    Storage.setValue("doseTenths", 85);
    Storage.setValue("yield", 16);
    Settings.moveOldValues();
    Test.assertEqual(85, Settings.getDose());
    Test.assertEqual(16, Settings.getYield());
    Settings.setBasket(false, 18);
    Test.assertEqual(180, Settings.getDose());
    Test.assertEqual(36, Settings.getYield());

    // Only once
    Settings.moveOldValues();
    Test.assertEqual(180, Settings.getDose());
    clearAll();
    return true;
}

// The button itself: ready, countdown, first drops, extraction, results
(:test)
function buttonGoesThroughTheShot(logger as Logger) as Boolean {
    clearAll();
    var shot = new Shot();
    var view = new EasyBrewView(shot);
    var delegate = new EasyBrewDelegate(shot, view);
    delegate.pressStart(System.getTimer());
    Test.assertEqual(STATE_COUNTDOWN as Number, shot.getState() as Number);
    Test.assert(delegate.onBack());
    Test.assertEqual(STATE_READY as Number, shot.getState() as Number);
    Test.assert(!delegate.onBack());

    Settings.setStartDelay(0);
    delegate.pressStart(System.getTimer());
    Test.assertEqual(STATE_FIRST_DROPS as Number, shot.getState() as Number);
    delegate.onTick();
    delegate.pressStart(System.getTimer());
    delegate.pressStart(System.getTimer());
    Test.assertEqual(STATE_RESULTS as Number, shot.getState() as Number);
    Test.assertEqual(6, view.getRows().size());
    Test.assertEqual(1, ShotHistory.getAll().size());

    new NewShotDelegate(shot).onResponse(WatchUi.CONFIRM_NO);
    Test.assertEqual(STATE_RESULTS as Number, shot.getState() as Number);
    new NewShotDelegate(shot).onResponse(WatchUi.CONFIRM_YES);
    Test.assertEqual(STATE_READY as Number, shot.getState() as Number);

    // Back goes to Ready first and only then out of the app, the shot stays saved
    Settings.setVibration(false);
    delegate.pressStart(System.getTimer());
    delegate.pressStart(System.getTimer());
    delegate.pressStart(System.getTimer());
    Test.assertEqual(STATE_RESULTS as Number, shot.getState() as Number);
    Test.assert(delegate.onBack());
    Test.assertEqual(STATE_READY as Number, shot.getState() as Number);
    Test.assertEqual(2, ShotHistory.getAll().size());
    Test.assert(!delegate.onBack());
    clearAll();
    return true;
}

// Double only at the end of the extraction, also when the range is just a second long
(:test)
function endOfExtractionIsDouble(logger as Logger) as Boolean {
    clearAll();
    Settings.setStartDelay(0);
    Settings.setExtractionMin(22);
    Settings.setExtractionMax(23);
    var shot = new Shot();
    var delegate = new EasyBrewDelegate(shot, new EasyBrewView(shot));
    Test.assertEqual(0, delegate.countPulses(4, 5));

    shot.start(0, 0);
    Test.assertEqual(0, delegate.countPulses(3, 4));
    Test.assertEqual(1, delegate.countPulses(4, 5));
    Test.assertEqual(0, delegate.countPulses(5, 6));
    Test.assertEqual(1, delegate.countPulses(9, 10));

    shot.press(8000);
    Test.assertEqual(0, delegate.countPulses(4, 5));
    Test.assertEqual(0, delegate.countPulses(20, 21));
    Test.assertEqual(1, delegate.countPulses(21, 22));
    Test.assertEqual(2, delegate.countPulses(22, 23));
    Test.assertEqual(0, delegate.countPulses(23, 24));

    // Both limits at once, the end matters more
    Settings.setExtractionMin(23);
    Test.assertEqual(2, delegate.countPulses(22, 23));
    clearAll();
    return true;
}

(:test)
function vibrationCanBeOff(logger as Logger) as Boolean {
    clearAll();
    Test.assert(Settings.isVibrationOn());
    var menu = new SettingsMenu();
    var delegate = new SettingsMenuDelegate(menu);
    var item = menu.getItem(menu.findItemById(:vibration)) as CompactMenuItem;
    Test.assertEqual("Vibration: On", item.getText());
    delegate.onSelect(item);
    Test.assert(!Settings.isVibrationOn());
    Test.assertEqual("Vibration: Off", item.getText());
    delegate.onSelect(item);
    Test.assert(Settings.isVibrationOn());
    clearAll();
    return true;
}

// The simulated time goes far over the limit, nothing may crash
(:test)
function backlightIsGivenUp(logger as Logger) as Boolean {
    Backlight.start(1000);
    for (var now = 1000; now < 200000; now += 1000) {
        Backlight.keepOn(now);
    }
    logger.debug("backlight still allowed: " + Backlight.isAllowed());
    Backlight.keepOn(1001 + Backlight.LONGEST_MS);
    Test.assert(!Backlight.isAllowed());
    return true;
}

(:test)
function lastThreeShotsAreKept(logger as Logger) as Boolean {
    clearAll();
    for (var i = 1; i <= 4; i++) {
        var shot = new Shot();
        shot.start(0, 0);
        shot.press(i * 1000);
        shot.press(i * 1000 + 21000);
        ShotHistory.add(shot);
        // A later change does not touch the saved shot
        Settings.setFirstDropsMax(10 + i);
    }
    var shots = ShotHistory.getAll();
    Test.assertEqual(3, shots.size());
    Test.assertEqual(4, shots[0].firstDrops);
    Test.assertEqual(21, shots[0].extraction);
    Test.assertEqual(13, shots[0].firstDropsMax);
    Test.assertEqual(2, shots[2].firstDrops);
    clearAll();
    return true;
}
