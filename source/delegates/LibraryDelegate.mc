import Toybox.Lang;
import Toybox.WatchUi;

// Library buttons: UP/DOWN browse, START counts the shown Dhikr in Quick
// Count, hold UP opens its menu (start, target, default target), BACK Home.
class LibraryDelegate extends WatchUi.BehaviorDelegate {
    private var _view as LibraryView;

    function initialize(view as LibraryView) {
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
        var entry = _view.getSelected();
        if (entry != null) {
            Navigator.openDhikr(entry.id, false);
        }
        return true;
    }

    function onMenu() as Boolean {
        var entry = _view.getSelected();
        if (entry != null) {
            LibraryMenus.open(entry);
        }
        return true;
    }
}

// Applies a target to one library entry; passed to the target menus as a callback.
class LibraryTargetSetter {
    private var _id as String;

    function initialize(id as String) {
        _id = id;
    }

    function apply(target as Number) as Boolean {
        return getApp().getLibrary().setTarget(_id, target);
    }
}

module LibraryMenus {

    function open(entry as Dhikr) as Void {
        var library = getApp().getLibrary();
        // Short fixed title: long Dhikr names do not fit the menu header.
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.LibraryMenuTitle) });
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.LibraryStart), null, :start, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.MenuTarget),
            CounterMenus.targetLabel(library.targetFor(entry.id)), :target, null));
        if (library.hasOwnTarget(entry.id)) {
            menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.LibraryDefaultTarget),
                CounterMenus.targetLabel(entry.defaultTarget), :reset, null));
        }
        WatchUi.pushView(menu, new LibraryMenuDelegate(entry), WatchUi.SLIDE_UP);
    }
}

class LibraryMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _entry as Dhikr;

    function initialize(entry as Dhikr) {
        Menu2InputDelegate.initialize();
        _entry = entry;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        var library = getApp().getLibrary();
        if (id == :start) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            Navigator.openDhikr(_entry.id, false);
        } else if (id == :target) {
            var setter = new LibraryTargetSetter(_entry.id);
            WatchUi.switchToView(CounterMenus.buildTargetMenu(),
                new TargetMenuDelegate(setter.method(:apply), library.targetFor(_entry.id)), WatchUi.SLIDE_LEFT);
        } else if (id == :reset) {
            library.resetTarget(_entry.id);
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        }
    }
}
