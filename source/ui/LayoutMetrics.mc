import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;

// Screen geometry measured at runtime from the drawing context. Views lay out
// in percentages of these values; no fenix 6 Pro dimensions are hardcoded.
class LayoutMetrics {
    var width as Number;
    var height as Number;
    var centerX as Number;
    var centerY as Number;
    var isRound as Boolean;

    function initialize(dc as Dc) {
        width = dc.getWidth();
        height = dc.getHeight();
        centerX = width / 2;
        centerY = height / 2;
        isRound = System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND;
    }

    function pctWidth(percent as Number) as Number {
        return width * percent / 100;
    }

    function pctHeight(percent as Number) as Number {
        return height * percent / 100;
    }

    // Usable half-width of the display at screen row y. On round screens this
    // is the half-chord of the circle, so text near the top and bottom is kept
    // inside the bezel.
    function halfWidthAt(y as Number) as Number {
        if (!isRound) {
            return centerX;
        }
        return DrawingUtils.chordHalfWidth(centerX, y - centerY);
    }
}
