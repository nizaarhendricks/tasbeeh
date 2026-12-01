import Toybox.Lang;

// Small numeric helpers. Written locally rather than using Math.min/max/abs
// additions from SDK 9.3.0, which are not available at the fenix 6 Pro's API 3.4.
module NumberUtils {

    // Wraps any integer (including negatives) into the range 0..size-1.
    function wrapIndex(value as Number, size as Number) as Number {
        if (size <= 0) {
            return 0;
        }
        return ((value % size) + size) % size;
    }

    function maxOf(a as Number, b as Number) as Number {
        return (a > b) ? a : b;
    }

    function minOf(a as Number, b as Number) as Number {
        return (a < b) ? a : b;
    }

    // 1234567 -> "1,234,567". For text fonts only: Garmin number fonts may
    // lack the comma glyph, so the big counter shows plain digits.
    function formatThousands(value as Number) as String {
        var negative = value < 0;
        var v = value.abs();
        var text = "";
        while (v >= 1000) {
            text = "," + (v % 1000).format("%03d") + text;
            v = v / 1000;
        }
        text = v.toString() + text;
        return negative ? "-" + text : text;
    }

    // Seconds as "m:ss", or "h:mm:ss" from one hour.
    function formatDuration(seconds as Number) as String {
        var s = (seconds < 0) ? 0 : seconds;
        var hours = s / 3600;
        var minutes = (s % 3600) / 60;
        var secs = s % 60;
        if (hours > 0) {
            return Lang.format("$1$:$2$:$3$", [hours, minutes.format("%02d"), secs.format("%02d")]);
        }
        return Lang.format("$1$:$2$", [minutes, secs.format("%02d")]);
    }
}
