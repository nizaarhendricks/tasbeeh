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
}
