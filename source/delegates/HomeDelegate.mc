import Toybox.Lang;
import Toybox.WatchUi;

// fenix 6 Pro mapping: UP/DOWN move the selection, START opens it,
// hold UP opens Settings, BACK exits the app (system default at the root view).
// On touch devices, swipes map to next/previous page and a tap to select.
class HomeDelegate extends WatchUi.BehaviorDelegate {
    private var _view as HomeView;

    function initialize(view as HomeView) {
        BehaviorDelegate.initialize();
        _view = view;
    }

    function onNextPage() as Boolean {
        _view.moveSelection(1);
        return true;
    }

    function onPreviousPage() as Boolean {
        _view.moveSelection(-1);
        return true;
    }

    function onSelect() as Boolean {
        Navigator.open(_view.getSelectedDestination());
        return true;
    }

    function onMenu() as Boolean {
        Navigator.open(Navigator.DEST_SETTINGS);
        return true;
    }
}
