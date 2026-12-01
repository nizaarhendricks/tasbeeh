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

    // The DOWN button itself (not "next page"), so a swipe on touchscreen
    // watches never adds a count.
    function onKey(keyEvent as KeyEvent) as Boolean {
        if (keyEvent.getKey() == WatchUi.KEY_DOWN) {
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

    // Swipe up on touchscreen watches: ignored on the counter.
    function onNextPage() as Boolean {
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
