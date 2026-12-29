import Toybox.Application;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Test;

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
    Storage.clearValues();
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

    shot.press(0);
    shot.tick(28000);
    checkScreen(logger, "first drops", view);
    shot.press(28000);
    shot.tick(128000);
    checkScreen(logger, "extraction", view);
    shot.press(128000);
    view.prepareResults();
    checkScreen(logger, "results grind", view);

    Settings.setBasket(false, 18);
    Settings.setDose(28);
    view.prepareResults();
    checkScreen(logger, "results dose", view);
    Storage.clearValues();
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

    var grind = new GrindInput(120);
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
    return true;
}

(:test)
function settingsAreKeptAndReset(logger as Logger) as Boolean {
    Storage.clearValues();
    Test.assertEqual(25, Settings.getTotalMin());
    Test.assertEqual(35, Settings.getTotalMax());

    var menu = new SettingsMenu();
    var delegate = new SettingsMenuDelegate(menu);
    delegate.onFirstDropsMax(15);
    delegate.onYield(40);
    delegate.onGrind(125);
    Test.assertEqual(40, Settings.getTotalMax());
    Test.assertEqual(40, Settings.getYield());
    Test.assertEqual(125, Settings.getGrind());

    Settings.resetTimes();
    Test.assertEqual(35, Settings.getTotalMax());
    Test.assertEqual(40, Settings.getYield());
    Storage.clearValues();
    return true;
}

(:test)
function basketFillsDoseAndYield(logger as Logger) as Boolean {
    Storage.clearValues();
    Test.assertEqual(18, Settings.getDose());
    Test.assertEqual(36, Settings.getYield());

    Settings.setBasket(true, 8);
    Test.assertEqual(8, Settings.getBasket());
    Test.assertEqual(8, Settings.getDose());
    Test.assertEqual(16, Settings.getYield());

    // The same basket again keeps the user's dose
    Settings.setDose(7);
    Settings.setBasket(true, 8);
    Test.assertEqual(7, Settings.getDose());

    Settings.setBasket(false, 20);
    Test.assertEqual(20, Settings.getDose());
    Test.assertEqual(40, Settings.getYield());
    Test.assertEqual(8, Settings.getBasketSize(true));
    Storage.clearValues();
    return true;
}

// The button itself: ready, first drops, extraction, results, ready
(:test)
function buttonStartsTheNextShot(logger as Logger) as Boolean {
    var shot = new Shot();
    var view = new EasyBrewView(shot);
    var delegate = new EasyBrewDelegate(shot, view);
    delegate.onSelect();
    delegate.onTick();
    delegate.onSelect();
    delegate.onSelect();
    Test.assertEqual(STATE_RESULTS as Number, shot.getState() as Number);
    Test.assertEqual(6, view.getRows().size());
    delegate.onSelect();
    Test.assertEqual(STATE_READY as Number, shot.getState() as Number);
    delegate.onSelect();
    Test.assertEqual(STATE_FIRST_DROPS as Number, shot.getState() as Number);
    delegate.onSelect();
    delegate.onSelect();
    return true;
}
