import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// The only source of "now" for services. Unit tests substitute TestClock so
// midnight and duration behaviour can be tested deterministically.
class Clock {

    function initialize() {
    }

    // Seconds since the Unix epoch.
    function nowSeconds() as Number {
        return Time.now().value();
    }

    // Local calendar date (YYYYMMDD) of the given moment, using the watch's
    // current time zone.
    function dateKeyFor(seconds as Number) as Number {
        var info = Gregorian.info(new Time.Moment(seconds), Time.FORMAT_SHORT);
        return DateUtils.composeDateKey(info.year as Number, info.month as Number, info.day as Number);
    }

    function monthKeyFor(seconds as Number) as Number {
        return DateUtils.monthKeyOf(dateKeyFor(seconds));
    }
}
