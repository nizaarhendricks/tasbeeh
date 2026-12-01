import Toybox.Lang;
import Toybox.WatchUi;

// Salah Tasbeeh buttons (same pattern as Quick Count):
//   START    count (or resume, when paused); at 99 the completion screen opens
//   DOWN     count too, so presses can be shared between two buttons (D11)
//   UP       undo, crossing back into the previous phrase if needed
//   hold UP  menu: pause/resume, restart stage, restart Tasbeeh, end session
//   BACK     leave; the session stays saved and can be resumed from Home
class SalahTasbeehDelegate extends WatchUi.BehaviorDelegate {
    private var _salah as SalahTasbeehService;
    private var _counting as CountingService;

    function initialize(salah as SalahTasbeehService, counting as CountingService) {
        BehaviorDelegate.initialize();
        _salah = salah;
        _counting = counting;
    }

    function onSelect() as Boolean {
        return countPress();
    }

    // DOWN counts too (D11). On button-only watches the system delivers the
    // DOWN button as "next page" (below), so it is counted there. On
    // touchscreen watches "next page" can be a swipe, so only the physical
    // DOWN key counts. Each press takes exactly one of the two paths.
    function onKey(keyEvent as KeyEvent) as Boolean {
        if (DeviceCapabilities.hasTouchScreen() && keyEvent.getKey() == WatchUi.KEY_DOWN) {
            return countPress();
        }
        return false;
    }

    private function countPress() as Boolean {
        var haptics = getApp().getHaptics();
        if (_salah.isPaused()) {
            _counting.resume();
            haptics.onResumed();
            WatchUi.requestUpdate();
            return true;
        }
        var result = _salah.increment();
        // Milestones within a stage follow the number on screen.
        haptics.onCount(result, (result == CountResult.SESSION_COMPLETE) ? Constants.SALAH_TOTAL : _salah.stageCount());
        if (result == CountResult.SESSION_COMPLETE) {
            Navigator.showCompletion(_counting.getLastCompletedDuration());
            return true;
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        getApp().getHaptics().onUndo(_salah.undo());
        WatchUi.requestUpdate();
        return true;
    }

    // DOWN on button-only watches; ignored on touchscreen watches, where it
    // may be a swipe.
    function onNextPage() as Boolean {
        if (!DeviceCapabilities.hasTouchScreen()) {
            return countPress();
        }
        return true;
    }

    function onMenu() as Boolean {
        CounterMenus.openSalah(_salah, _counting);
        return true;
    }

    function onBack() as Boolean {
        _counting.leaveCounter();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}

// Salah menu (hold UP).
class SalahMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _salah as SalahTasbeehService;
    private var _counting as CountingService;

    function initialize(salah as SalahTasbeehService, counting as CountingService) {
        Menu2InputDelegate.initialize();
        _salah = salah;
        _counting = counting;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :pause) {
            _counting.togglePause();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :restartStage) {
            WatchUi.switchToView(new WatchUi.Confirmation(Res.str(Rez.Strings.ConfirmRestartStage)),
                new SalahRestartConfirmDelegate(_salah, false), WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :restartSession) {
            WatchUi.switchToView(new WatchUi.Confirmation(Res.str(Rez.Strings.ConfirmRestartSession)),
                new SalahRestartConfirmDelegate(_salah, true), WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :end) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            // Saves progress so far as an incomplete record. If saving fails
            // the session stays open and the screen shows "NOT SAVED".
            if (_counting.endSession()) {
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
            }
        }
    }
}

// Restart stage / restart Tasbeeh confirmation. Closes itself after a response.
class SalahRestartConfirmDelegate extends WatchUi.ConfirmationDelegate {
    private var _salah as SalahTasbeehService;
    private var _wholeSession as Boolean;

    function initialize(salah as SalahTasbeehService, wholeSession as Boolean) {
        ConfirmationDelegate.initialize();
        _salah = salah;
        _wholeSession = wholeSession;
    }

    function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            if (_wholeSession) {
                _salah.restartSession();
            } else {
                _salah.restartStage();
            }
        }
        return true;
    }
}

// Completion screen: START begins a new Tasbeeh, BACK returns Home.
class CompletionDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onSelect() as Boolean {
        Navigator.openCounter(Constants.SESSION_SALAH, true);
        return true;
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
