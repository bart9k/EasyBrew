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
        Test.assertEqualMessage(Advice.decide(c[0], 25, 35, c[1] * 10, c[2]) as Number, c[3], "case " + i);
    }
    // Half a gram over the tolerance is enough
    Test.assertEqual(Advice.FAST_GRIND as Number, Advice.decide(24, 25, 35, 160, 18) as Number);
    Test.assertEqual(Advice.FAST_DOSE as Number, Advice.decide(24, 25, 35, 159, 18) as Number);
    return true;
}

(:test)
function adviceTexts(logger as Logger) as Boolean {
    checkLines(["Too fast.", "Grind finer."], Advice.getLines(Advice.FAST_GRIND, 180, 18, 0));
    checkLines(["Too fast.", "Last grind 12.", "Go a bit finer."], Advice.getLines(Advice.FAST_GRIND, 180, 18, 120));
    checkLines(["Too fast.", "Use 18 g, not 6 g."], Advice.getLines(Advice.FAST_DOSE, 60, 18, 120));
    checkLines(["Too fast.", "Use 18 g, not 15.5 g."], Advice.getLines(Advice.FAST_DOSE, 155, 18, 0));
    checkLines(["Great timing.", "Enjoy!"], Advice.getLines(Advice.GOOD, 180, 18, 120));
    checkLines(["Too slow.", "Use 18 g, not 22 g."], Advice.getLines(Advice.SLOW_DOSE, 220, 18, 0));
    checkLines(["Too slow.", "Use 8 g, not 18 g."], Advice.getLines(Advice.SLOW_DOSE, 180, 8, 0));
    checkLines(["Too slow.", "Grind coarser."], Advice.getLines(Advice.SLOW_GRIND, 180, 18, 0));
    checkLines(["Too slow.", "Last grind 12.5.", "Go a bit coarser."], Advice.getLines(Advice.SLOW_GRIND, 180, 18, 125));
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
    shot.start(1000, 0);
    Test.assertEqual(STATE_FIRST_DROPS as Number, shot.getState() as Number);
    Test.assert(!shot.tick(1900));
    Test.assert(shot.tick(2000));
    Test.assertEqual(700, shot.getTimeToNextSecond(5300));
    Test.assertEqual(1000, shot.getTimeToNextSecond(6000));

    // Extraction has its own seconds from the press, not from the start
    shot.press(5700);
    Test.assertEqual(STATE_EXTRACTION as Number, shot.getState() as Number);
    Test.assert(!shot.tick(6600));
    Test.assert(shot.tick(6700));
    Test.assertEqual(1, shot.getExtraction());
    shot.press(20800);
    Test.assertEqual(STATE_RESULTS as Number, shot.getState() as Number);
    Test.assertEqual(4, shot.getFirstDrops());
    Test.assertEqual(15, shot.getExtraction());
    Test.assertEqual(19, shot.getTotal());

    // The button does not leave the results
    shot.press(30000);
    Test.assertEqual(STATE_RESULTS as Number, shot.getState() as Number);
    shot.reset();
    Test.assertEqual(STATE_READY as Number, shot.getState() as Number);
    Test.assertEqual(0, shot.getTotal());
    Test.assert(!shot.tick(40000));
    return true;
}

(:test)
function countdownBeforeTheShot(logger as Logger) as Boolean {
    var shot = new Shot();
    shot.start(1000, 3);
    Test.assertEqual(STATE_COUNTDOWN as Number, shot.getState() as Number);
    Test.assertEqual(3, shot.getCountdown());
    Test.assertEqual(1000, shot.getTimeToNextSecond(1000));
    Test.assert(!shot.tick(1900));
    Test.assert(shot.tick(2000));
    Test.assertEqual(2, shot.getCountdown());
    Test.assertEqual(500, shot.getTimeToNextSecond(2500));

    // The button does nothing yet
    shot.press(2500);
    Test.assertEqual(STATE_COUNTDOWN as Number, shot.getState() as Number);

    // A late timer does not move the start
    Test.assert(shot.tick(4040));
    Test.assertEqual(STATE_FIRST_DROPS as Number, shot.getState() as Number);
    Test.assertEqual(0, shot.getFirstDrops());
    Test.assert(shot.isCountdownOver());
    Test.assert(shot.tick(5000));
    Test.assertEqual(1, shot.getFirstDrops());
    Test.assert(!shot.isCountdownOver());

    shot.start(9000, 3);
    shot.reset();
    Test.assertEqual(STATE_READY as Number, shot.getState() as Number);
    return true;
}

(:test)
function yieldKeepsTheRatio(logger as Logger) as Boolean {
    Test.assertEqual(32, Settings.scaleYield(160, 180, 36));
    Test.assertEqual(40, Settings.scaleYield(200, 180, 36));
    Test.assertEqual(37, Settings.scaleYield(185, 180, 36));
    Test.assertEqual(Settings.YIELD_HIGHEST, Settings.scaleYield(400, 10, 36));
    return true;
}

(:test)
function tenthsFormat(logger as Logger) as Boolean {
    Test.assertEqual("12", Settings.formatTenths(120));
    Test.assertEqual("12.5", Settings.formatTenths(125));
    Test.assertEqual("0.5", Settings.formatTenths(5));
    return true;
}
