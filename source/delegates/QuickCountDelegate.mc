import Toybox.Lang;
import Toybox.WatchUi;

// fenix 6 Pro mapping on the counter:
//   START    count (or resume, when paused)
//   DOWN     count too, so presses can be shared between two buttons (D11)
//   UP       undo
//   hold UP  counter menu: pause/resume, target, reset, end session
//   BACK     leave; the session stays saved and can be resumed from Home
class QuickCountDelegate extends WatchUi.BehaviorDelegate {
    private var _service as CountingService;

    function initialize(service as CountingService) {
        BehaviorDelegate.initialize();
        _service = service;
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
        if (_service.isPaused()) {
            _service.resume();
            haptics.onResumed();
        } else {
            var result = _service.increment();
            haptics.onCount(result, _service.getCount());
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        getApp().getHaptics().onUndo(_service.undo());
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
        CounterMenus.openMain(_service);
        return true;
    }

    function onBack() as Boolean {
        _service.leaveCounter();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
