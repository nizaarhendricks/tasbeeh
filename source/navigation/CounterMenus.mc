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

    function openSalah(salah as SalahTasbeehService, counting as CountingService) as Void {
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.MenuSalah) });
        var pauseLabel = counting.isPaused() ? Rez.Strings.MenuResume : Rez.Strings.MenuPause;
        menu.addItem(new WatchUi.MenuItem(Res.str(pauseLabel), null, :pause, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.MenuRestartStage), null, :restartStage, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.MenuRestartSession), null, :restartSession, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.MenuEnd), null, :end, null));
        WatchUi.pushView(menu, new SalahMenuDelegate(salah, counting), WatchUi.SLIDE_UP);
    }

    // D3: another kind of session has counts. Offer to resume it or to save
    // it and start the requested counter.
    function openConflict(counting as CountingService, active as DhikrSession, wantedKind as Number) as Void {
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.ConflictTitle) });
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.ConflictResume), sessionSummary(active), :resume, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.ConflictNew), kindName(wantedKind), :startNew, null));
        WatchUi.pushView(menu, new SessionConflictDelegate(counting, wantedKind), WatchUi.SLIDE_UP);
    }

    function kindName(kind as Number) as String {
        return Res.str((kind == Constants.SESSION_SALAH) ? Rez.Strings.MenuSalah : Rez.Strings.MenuQuickCount);
    }

    // e.g. "Quick Count: 18" or "Salah Tasbeeh: 45/99".
    function sessionSummary(session as DhikrSession) as String {
        return kindName(session.kind) + ": " + progressText(session);
    }

    function progressText(session as DhikrSession) as String {
        if (session.kind == Constants.SESSION_SALAH) {
            return session.position.toString() + "/" + Constants.SALAH_TOTAL.toString();
        }
        return NumberUtils.formatThousands(session.position);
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
