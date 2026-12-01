import Toybox.Lang;
import Toybox.WatchUi;

// Builds the counter's native menus. Native Menu2 is used deliberately here:
// it is what fenix users expect for settings-style lists.
module CounterMenus {

    function openMain(service as CountingService) as Void {
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.MenuQuickCount) });
        var pauseLabel = service.isPaused() ? Rez.Strings.MenuResume : Rez.Strings.MenuPause;
        menu.addItem(new WatchUi.MenuItem(Res.str(pauseLabel), null, :pause, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.MenuTarget), targetLabel(service.getTarget()), :target, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.MenuReset), null, :reset, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.MenuEnd), null, :end, null));
        WatchUi.pushView(menu, new CounterMenuDelegate(service), WatchUi.SLIDE_UP);
    }

    function buildTargetMenu(service as CountingService) as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.MenuTarget) });
        var presets = Constants.targetPresets();
        for (var i = 0; i < presets.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(targetLabel(presets[i]), null, presets[i], null));
        }
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.TargetCustom), null, :custom, null));
        return menu;
    }

    function targetLabel(target as Number) as String {
        return (target == 0) ? Res.str(Rez.Strings.NoTarget) : NumberUtils.formatThousands(target);
    }
}
