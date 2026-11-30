import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;

// Single place that answers "what can this watch do?". Views and services ask
// here instead of querying System or Attention directly, so device differences
// are handled once. Every newer-API field is guarded with a `has` check.
module DeviceCapabilities {

    function screenWidth() as Number {
        return System.getDeviceSettings().screenWidth;
    }

    function screenHeight() as Number {
        return System.getDeviceSettings().screenHeight;
    }

    function isRoundScreen() as Boolean {
        return System.getDeviceSettings().screenShape == System.SCREEN_SHAPE_ROUND;
    }

    function hasTouchScreen() as Boolean {
        return System.getDeviceSettings().isTouchScreen;
    }

    // True when the hardware/API exposes a vibration motor.
    function hasVibrationMotor() as Boolean {
        return Attention has :vibrate;
    }

    // The user's own system-wide vibration preference.
    function isVibrationEnabledBySystem() as Boolean {
        return System.getDeviceSettings().vibrateOn;
    }

    // AMOLED devices require burn-in protection; MIP devices do not.
    function isAmoled() as Boolean {
        var settings = System.getDeviceSettings();
        if (settings has :requiresBurnInProtection) {
            return settings.requiresBurnInProtection == true;
        }
        return false;
    }

    function apiVersion() as String {
        var v = System.getDeviceSettings().monkeyVersion;
        return Lang.format("$1$.$2$.$3$", [v[0], v[1], v[2]]);
    }

    // One-line summary used by the debug startup log.
    function describe() as String {
        return Lang.format("$1$x$2$ $3$ | touch=$4$ | vibration=$5$ (system $6$) | amoled=$7$ | API $8$", [
            screenWidth(),
            screenHeight(),
            isRoundScreen() ? "round" : "rect",
            hasTouchScreen(),
            hasVibrationMotor(),
            isVibrationEnabledBySystem() ? "on" : "off",
            isAmoled(),
            apiVersion()
        ]);
    }
}
