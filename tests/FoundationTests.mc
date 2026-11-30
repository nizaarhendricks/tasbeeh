import Toybox.Lang;
import Toybox.Test;

// Phase 1 unit tests: pure helpers used by navigation and drawing.
// Run with: ./scripts/build.sh test

(:test)
function testWrapIndexInRange(logger as Logger) as Boolean {
    Test.assertEqual(NumberUtils.wrapIndex(3, 7), 3);
    Test.assertEqual(NumberUtils.wrapIndex(0, 7), 0);
    return true;
}

(:test)
function testWrapIndexWrapsBothDirections(logger as Logger) as Boolean {
    Test.assertEqual(NumberUtils.wrapIndex(-1, 7), 6);
    Test.assertEqual(NumberUtils.wrapIndex(7, 7), 0);
    Test.assertEqual(NumberUtils.wrapIndex(-15, 7), 6);
    return true;
}

(:test)
function testWrapIndexEmptySizeIsSafe(logger as Logger) as Boolean {
    Test.assertEqual(NumberUtils.wrapIndex(5, 0), 0);
    return true;
}

(:test)
function testMinMax(logger as Logger) as Boolean {
    Test.assertEqual(NumberUtils.maxOf(2, 5), 5);
    Test.assertEqual(NumberUtils.minOf(2, 5), 2);
    Test.assertEqual(NumberUtils.maxOf(-3, -3), -3);
    return true;
}

(:test)
function testArcEndDegreesQuarters(logger as Logger) as Boolean {
    Test.assertEqual(DrawingUtils.arcEndDegrees(0.0), 90);
    Test.assertEqual(DrawingUtils.arcEndDegrees(0.25), 0);
    Test.assertEqual(DrawingUtils.arcEndDegrees(0.5), 270);
    Test.assertEqual(DrawingUtils.arcEndDegrees(0.75), 180);
    Test.assertEqual(DrawingUtils.arcEndDegrees(1.0), 90);
    return true;
}

(:test)
function testArcEndDegreesClampsOutOfRange(logger as Logger) as Boolean {
    Test.assertEqual(DrawingUtils.arcEndDegrees(-0.5), 90);
    Test.assertEqual(DrawingUtils.arcEndDegrees(1.5), 90);
    return true;
}

(:test)
function testChordHalfWidth(logger as Logger) as Boolean {
    Test.assertEqual(DrawingUtils.chordHalfWidth(130, 0), 130);
    Test.assertEqual(DrawingUtils.chordHalfWidth(130, 78), 104);
    Test.assertEqual(DrawingUtils.chordHalfWidth(130, -78), 104);
    Test.assertEqual(DrawingUtils.chordHalfWidth(130, 130), 0);
    Test.assertEqual(DrawingUtils.chordHalfWidth(130, 200), 0);
    return true;
}

(:test)
function testHomeDestinationsAreCompleteAndUnique(logger as Logger) as Boolean {
    var dests = Navigator.homeDestinations();
    Test.assertEqual(dests.size(), 7);
    for (var i = 0; i < dests.size(); i++) {
        Test.assertEqual(dests.indexOf(i) >= 0, true);
        var phase = Navigator.plannedPhaseFor(dests[i]);
        Test.assertMessage(phase >= 2 && phase <= 7, "Unexpected phase for destination " + i);
    }
    return true;
}
