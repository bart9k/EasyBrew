import Toybox.Lang;
import Toybox.Test;

// Unit tests, compiled only with "monkeyc -t"

(:test)
function adviceFollowsTheTable(logger as Logger) as Boolean {
    // total, dose, basket, expected
    var cases = [
        [19, 18, 18, Advice.FAST_GRIND],
        [12, 6, 18, Advice.FAST_DOSE],
        [24, 16, 18, Advice.FAST_GRIND],
        [24, 15, 18, Advice.FAST_DOSE],
        [24, 22, 18, Advice.FAST_GRIND],
        [25, 18, 18, Advice.GOOD],
        [35, 6, 18, Advice.GOOD],
        [36, 18, 18, Advice.SLOW_GRIND],
        [36, 20, 18, Advice.SLOW_GRIND],
        [36, 21, 18, Advice.SLOW_DOSE],
        [36, 6, 18, Advice.SLOW_GRIND],
        // Single basket, tolerance is only 1 g
        [24, 7, 8, Advice.FAST_GRIND],
        [24, 6, 8, Advice.FAST_DOSE],
        [36, 9, 8, Advice.SLOW_GRIND],
        [36, 10, 8, Advice.SLOW_DOSE],
        [24, 11, 12, Advice.FAST_GRIND],
        [24, 10, 12, Advice.FAST_DOSE],
        [24, 11, 13, Advice.FAST_GRIND]
    ] as Array<Array<Number> >;
    for (var i = 0; i < cases.size(); i++) {
        var c = cases[i];
        Test.assertEqualMessage(Advice.decide(c[0], 25, 35, c[1], c[2]) as Number, c[3], "case " + i);
    }
    return true;
}

(:test)
function adviceTexts(logger as Logger) as Boolean {
    checkLines(["Too fast.", "Grind finer."], Advice.getLines(Advice.FAST_GRIND, 18, 18, 0));
    checkLines(["Too fast.", "Last grind 12.", "Go a bit finer."], Advice.getLines(Advice.FAST_GRIND, 18, 18, 120));
    checkLines(["Too fast.", "Use 18 g, not 6 g."], Advice.getLines(Advice.FAST_DOSE, 6, 18, 120));
    checkLines(["Good time.", "Change nothing."], Advice.getLines(Advice.GOOD, 18, 18, 120));
    checkLines(["Too slow.", "Use 18 g, not 22 g."], Advice.getLines(Advice.SLOW_DOSE, 22, 18, 0));
    checkLines(["Too slow.", "Use 8 g, not 18 g."], Advice.getLines(Advice.SLOW_DOSE, 18, 8, 0));
    checkLines(["Too slow.", "Grind coarser."], Advice.getLines(Advice.SLOW_GRIND, 18, 18, 0));
    checkLines(["Too slow.", "Last grind 12.5.", "Go a bit coarser."], Advice.getLines(Advice.SLOW_GRIND, 18, 18, 125));
    return true;
}

(:debug)
function checkLines(expected as Array<String>, actual as Array<String>) as Void {
    Test.assertEqual(expected.size(), actual.size());
    for (var i = 0; i < expected.size(); i++) {
        Test.assertEqual(expected[i], actual[i]);
    }
}

(:test)
function shotGoesThroughAllStates(logger as Logger) as Boolean {
    var shot = new Shot();
    shot.press(1000);
    Test.assertEqual(STATE_FIRST_DROPS as Number, shot.getState() as Number);
    Test.assert(!shot.tick(1900));
    Test.assert(shot.tick(2000));
    shot.press(5700);
    Test.assertEqual(STATE_EXTRACTION as Number, shot.getState() as Number);
    shot.press(20600);
    Test.assertEqual(STATE_RESULTS as Number, shot.getState() as Number);
    Test.assertEqual(4, shot.getFirstDrops());
    Test.assertEqual(15, shot.getExtraction());
    Test.assertEqual(19, shot.getTotal());

    // Next shot: ready first, everything from zero
    shot.press(30000);
    Test.assertEqual(STATE_READY as Number, shot.getState() as Number);
    Test.assertEqual(0, shot.getTotal());
    Test.assertEqual(0, shot.getFirstDrops());
    Test.assert(!shot.tick(40000));
    shot.press(50000);
    Test.assert(shot.tick(51000));
    Test.assertEqual(1, shot.getTotal());
    return true;
}

(:test)
function yieldKeepsTheRatio(logger as Logger) as Boolean {
    Test.assertEqual(32, Settings.scaleYield(16, 18, 36));
    Test.assertEqual(40, Settings.scaleYield(20, 18, 36));
    Test.assertEqual(Settings.YIELD_HIGHEST, Settings.scaleYield(40, 1, 36));
    return true;
}

(:test)
function grindFormat(logger as Logger) as Boolean {
    Test.assertEqual("12", Settings.formatGrind(120));
    Test.assertEqual("12.5", Settings.formatGrind(125));
    Test.assertEqual("0.5", Settings.formatGrind(5));
    return true;
}
