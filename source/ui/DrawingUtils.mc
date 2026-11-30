import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

// Shared drawing components. Pure geometry helpers are separated from the
// drawing calls so they can be unit-tested without a display.
module DrawingUtils {

    function clampFraction(fraction as Float) as Float {
        if (fraction < 0.0) {
            return 0.0;
        }
        if (fraction > 1.0) {
            return 1.0;
        }
        return fraction;
    }

    // Garmin arc angles: 0 degrees is 3 o'clock and angles increase
    // counter-clockwise. Progress starts at 12 o'clock (90) and sweeps
    // clockwise, so the end angle is 90 minus the sweep, normalised to 0..359.
    function arcEndDegrees(fraction as Float) as Number {
        var sweep = (clampFraction(fraction) * 360.0).toNumber();
        return NumberUtils.wrapIndex(90 - sweep, 360);
    }

    // Half-length of a horizontal chord of a circle at vertical offset dy.
    function chordHalfWidth(radius as Number, dy as Number) as Number {
        var d = dy.abs();
        if (d >= radius) {
            return 0;
        }
        return Math.sqrt(radius * radius - d * d).toNumber();
    }

    // Returns the first font in `fonts` (largest first) that fits maxWidth,
    // or the last (smallest) font if none fit.
    function pickFittingFont(dc as Dc, text as String, fonts as Array<FontType>, maxWidth as Number) as FontType {
        for (var i = 0; i < fonts.size(); i++) {
            if (dc.getTextWidthInPixels(text, fonts[i]) <= maxWidth) {
                return fonts[i];
            }
        }
        return fonts[fonts.size() - 1];
    }

    // Returns the first font (largest first) in which every text fits maxWidth,
    // so a list keeps one consistent size instead of changing per entry.
    function pickFontFittingAll(dc as Dc, texts as Array<String>, fonts as Array<FontType>, maxWidth as Number) as FontType {
        for (var f = 0; f < fonts.size(); f++) {
            var fits = true;
            for (var t = 0; t < texts.size(); t++) {
                if (dc.getTextWidthInPixels(texts[t], fonts[f]) > maxWidth) {
                    fits = false;
                    break;
                }
            }
            if (fits) {
                return fonts[f];
            }
        }
        return fonts[fonts.size() - 1];
    }

    // Circular progress ring starting at 12 o'clock. Used by counters from Phase 2.
    function drawProgressRing(dc as Dc, cx as Number, cy as Number, radius as Number,
            thickness as Number, fraction as Float, color as ColorType, trackColor as ColorType) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setPenWidth(thickness);
        dc.setColor(trackColor, Graphics.COLOR_TRANSPARENT);
        dc.drawCircle(cx, cy, radius);

        var f = clampFraction(fraction);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        if (f >= 1.0) {
            dc.drawCircle(cx, cy, radius);
        } else if (f > 0.0) {
            var end = arcEndDegrees(f);
            if (end != 90) {
                dc.drawArc(cx, cy, radius, Graphics.ARC_CLOCKWISE, 90, end);
            }
        }
        dc.setPenWidth(1);
    }

    // Position indicator for vertical lists: dots along the right-hand bezel
    // on round screens, or a vertical column on rectangular screens.
    function drawScrollDots(dc as Dc, m as LayoutMetrics, count as Number, selected as Number) as Void {
        if (count <= 1) {
            return;
        }
        var margin = NumberUtils.maxOf(4, m.pctWidth(5));
        var dotSmall = NumberUtils.maxOf(2, m.width / 130);
        var dotLarge = dotSmall + 1;
        var mid = (count - 1) / 2.0;

        for (var i = 0; i < count; i++) {
            var x;
            var y;
            if (m.isRound) {
                var radians = (i - mid) * 6.0 * Math.PI / 180.0;
                var r = m.centerX - margin;
                x = m.centerX + (r * Math.cos(radians)).toNumber();
                y = m.centerY + (r * Math.sin(radians)).toNumber();
            } else {
                x = m.width - margin;
                y = m.centerY + ((i - mid) * m.pctHeight(4)).toNumber();
            }
            if (i == selected) {
                dc.setColor(Theme.COLOR_EMERALD, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, dotLarge);
            } else {
                dc.setColor(Theme.COLOR_TEXT_MUTED, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, dotSmall);
            }
        }
    }
}
