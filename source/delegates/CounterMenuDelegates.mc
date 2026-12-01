import Toybox.Lang;
import Toybox.WatchUi;

// Counter menu (hold UP).
class CounterMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _service as CountingService;

    function initialize(service as CountingService) {
        Menu2InputDelegate.initialize();
        _service = service;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :pause) {
            _service.togglePause();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :target) {
            WatchUi.switchToView(CounterMenus.buildTargetMenu(),
                new TargetMenuDelegate(_service.method(:setTarget), _service.getTarget()), WatchUi.SLIDE_LEFT);
        } else if (id == :reset) {
            WatchUi.switchToView(new WatchUi.Confirmation(Res.str(Rez.Strings.ConfirmReset)),
                new ResetConfirmDelegate(_service), WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :end) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            // If saving fails the session stays open and the counter shows "Not saved".
            if (_service.endSession()) {
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
            }
        }
    }
}

// Target choice: presets or custom. `onChosen` receives the target and
// returns whether it was applied (counter target or a library Dhikr target).
class TargetMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _onChosen as Method;
    private var _current as Number;

    function initialize(onChosen as Method, current as Number) {
        Menu2InputDelegate.initialize();
        _onChosen = onChosen;
        _current = current;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :custom) {
            var editor = new TargetEditor(_current > 0 ? _current : 100);
            var view = new CustomTargetView(editor);
            WatchUi.switchToView(view, new CustomTargetDelegate(_onChosen, editor, view), WatchUi.SLIDE_LEFT);
        } else if (id instanceof Number) {
            _onChosen.invoke(id as Number);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}

// Reset confirmation. The Confirmation view closes itself after a response.
class ResetConfirmDelegate extends WatchUi.ConfirmationDelegate {
    private var _service as CountingService;

    function initialize(service as CountingService) {
        ConfirmationDelegate.initialize();
        _service = service;
    }

    function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _service.reset();
        }
        return true;
    }
}

// Custom target editor: UP/DOWN change the digit, START moves right and
// confirms on the last digit, BACK moves left and cancels on the first.
class CustomTargetDelegate extends WatchUi.BehaviorDelegate {
    private var _onChosen as Method;
    private var _editor as TargetEditor;
    private var _view as CustomTargetView;

    function initialize(onChosen as Method, editor as TargetEditor, view as CustomTargetView) {
        BehaviorDelegate.initialize();
        _onChosen = onChosen;
        _editor = editor;
        _view = view;
    }

    function onPreviousPage() as Boolean {
        _editor.increase();
        _view.setInvalid(false);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        _editor.decrease();
        _view.setInvalid(false);
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        if (_editor.advance()) {
            if (_editor.isValid()) {
                _onChosen.invoke(_editor.value());
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
                return true;
            }
            _view.setInvalid(true);
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onBack() as Boolean {
        if (!_editor.back()) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        _view.setInvalid(false);
        WatchUi.requestUpdate();
        return true;
    }
}
