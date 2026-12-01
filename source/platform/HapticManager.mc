import Toybox.Attention;
import Toybox.Lang;
import Toybox.System;

// The only place in the app that vibrates. Applies the user's profile and the
// watch's own vibration setting, keeps a completion pattern from being cut
// off by ordinary counts, and never lets a vibration problem affect counting.
class HapticManager {
    private var _settings as SettingsService;
    private var _busyUntilMs as Number = 0;
    private var _busyPriority as Number = 0;

    function initialize(settings as SettingsService) {
        _settings = settings;
    }

    function onCount(result as Number, shown as Number) as Void {
        trigger(HapticPolicy.eventForCount(result, shown, _settings.getMilestoneInterval()));
    }

    function onUndo(result as Number) as Void {
        trigger(HapticPolicy.eventForUndo(result));
    }

    function onResumed() as Void {
        trigger(HapticEvent.RESUMED);
    }

    // Plays an event regardless of the profile (used by "Preview" in Settings),
    // still respecting the watch's own vibration setting.
    function preview(event as Number) as Void {
        if (isAvailable() && isSystemVibrationOn()) {
            play(event);
        }
    }

    function trigger(event as Number) as Void {
        if (!isAvailable()) {
            return;
        }
        var now = nowMs();
        if (!HapticPolicy.shouldPlay(event, _settings.getHapticProfile(), isSystemVibrationOn(),
                now, _busyUntilMs, _busyPriority)) {
            return;
        }
        play(event);
    }

    // ---- Overridable for tests ----------------------------------------------

    function isAvailable() as Boolean {
        return DeviceCapabilities.hasVibrationMotor();
    }

    function isSystemVibrationOn() as Boolean {
        return DeviceCapabilities.isVibrationEnabledBySystem();
    }

    function nowMs() as Number {
        return System.getTimer();
    }

    function vibrate(pattern as Array<Array<Number>>) as Void {
        var profiles = [] as Array<Attention.VibeProfile>;
        for (var i = 0; i < pattern.size(); i++) {
            profiles.add(new Attention.VibeProfile(pattern[i][0], pattern[i][1]));
        }
        Attention.vibrate(profiles);
    }

    // ---- Internals ----------------------------------------------------------

    private function play(event as Number) as Void {
        var pattern = HapticPolicy.patternFor(event);
        try {
            vibrate(pattern);
            _busyUntilMs = nowMs() + HapticPolicy.totalDurationMs(pattern);
            _busyPriority = HapticPolicy.priorityOf(event);
        } catch (e) {
            // Vibration must never interrupt counting.
            Log.info("Vibration failed for event " + event);
        }
    }
}
