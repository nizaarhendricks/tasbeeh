import Toybox.Lang;

// Digit-by-digit editor for a custom target (1..99999), the usual way to
// enter numbers with buttons on Garmin watches. UP/DOWN change the current
// digit, START moves right, BACK moves left.
class TargetEditor {
    private var _digits as Array<Number>;
    private var _position as Number = 0;

    function initialize(initial as Number) {
        var value = initial;
        if (value < 1) {
            value = 1;
        }
        if (value > Constants.MAX_TARGET) {
            value = Constants.MAX_TARGET;
        }
        _digits = [0, 0, 0, 0, 0] as Array<Number>;
        for (var i = Constants.TARGET_DIGITS - 1; i >= 0; i--) {
            _digits[i] = value % 10;
            value = value / 10;
        }
    }

    function increase() as Void {
        _digits[_position] = (_digits[_position] + 1) % 10;
    }

    function decrease() as Void {
        _digits[_position] = (_digits[_position] + 9) % 10;
    }

    // Moves to the next digit. Returns true when already on the last digit,
    // meaning the user has confirmed the value.
    function advance() as Boolean {
        if (_position < Constants.TARGET_DIGITS - 1) {
            _position += 1;
            return false;
        }
        return true;
    }

    // Moves to the previous digit. Returns false on the first digit, meaning
    // the user wants to cancel.
    function back() as Boolean {
        if (_position > 0) {
            _position -= 1;
            return true;
        }
        return false;
    }

    function position() as Number {
        return _position;
    }

    function digitAt(index as Number) as Number {
        return _digits[index];
    }

    function value() as Number {
        var total = 0;
        for (var i = 0; i < Constants.TARGET_DIGITS; i++) {
            total = total * 10 + _digits[i];
        }
        return total;
    }

    function isValid() as Boolean {
        return value() >= 1;
    }
}
