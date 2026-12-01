import Toybox.Lang;
import Toybox.WatchUi;

// Settings screens (native Menu2, as fenix users expect for settings).
//   Settings
//     Dhikr text    -> Arabic only / Arabic + transliteration
//     Vibration     -> Silent / Subtle / Balanced / Full
//     Milestones    -> Off / Every 10 / Every 33 / Every 100
//     Preview vibration -> play each pattern
//     About         version
module SettingsMenus {

    function open() as Void {
        var settings = getApp().getSettings();
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.MenuSettings) });
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.SettingDhikrText),
            dhikrTextName(settings.getDhikrText()), :dhikrText, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.SettingVibration),
            profileName(settings.getHapticProfile()), :vibration, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.SettingMilestones),
            milestoneName(settings.getMilestoneInterval()), :milestones, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.SettingPreview), null, :preview, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.SettingAbout),
            Lang.format(Res.str(Rez.Strings.AboutVersion), [Constants.APP_VERSION]), :about, null));
        WatchUi.pushView(menu, new SettingsMenuDelegate(), WatchUi.SLIDE_LEFT);
    }

    function dhikrTextMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.SettingDhikrText) });
        var choices = SettingsChoices.dhikrTextModes();
        for (var i = 0; i < choices.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(dhikrTextName(choices[i]), null, choices[i], null));
        }
        return menu;
    }

    function dhikrTextName(mode as Number) as String {
        return Res.str((mode == DhikrText.ARABIC_AND_LATIN) ? Rez.Strings.TextArabicLatin : Rez.Strings.TextArabicOnly);
    }

    function profileMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.SettingVibration) });
        var choices = SettingsChoices.profiles();
        for (var i = 0; i < choices.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(profileName(choices[i]), profileDescription(choices[i]), choices[i], null));
        }
        return menu;
    }

    function milestoneMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.SettingMilestones) });
        var choices = SettingsChoices.milestones();
        for (var i = 0; i < choices.size(); i++) {
            menu.addItem(new WatchUi.MenuItem(milestoneName(choices[i]), null, choices[i], null));
        }
        return menu;
    }

    function previewMenu() as WatchUi.Menu2 {
        var menu = new WatchUi.Menu2({ :title => Res.str(Rez.Strings.SettingPreview) });
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.PreviewCount), null, HapticEvent.COUNT, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.PreviewMilestone), null, HapticEvent.MILESTONE, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.PreviewStage), null, HapticEvent.STAGE_COMPLETE, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.PreviewSession), null, HapticEvent.SESSION_COMPLETE, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.PreviewUndo), null, HapticEvent.UNDO, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.PreviewError), null, HapticEvent.ERROR, null));
        menu.addItem(new WatchUi.MenuItem(Res.str(Rez.Strings.PreviewResumed), null, HapticEvent.RESUMED, null));
        return menu;
    }

    function profileName(profile as Number) as String {
        if (profile == HapticProfile.SILENT) {
            return Res.str(Rez.Strings.ProfileSilent);
        } else if (profile == HapticProfile.SUBTLE) {
            return Res.str(Rez.Strings.ProfileSubtle);
        } else if (profile == HapticProfile.BALANCED) {
            return Res.str(Rez.Strings.ProfileBalanced);
        }
        return Res.str(Rez.Strings.ProfileFull);
    }

    function profileDescription(profile as Number) as String {
        if (profile == HapticProfile.SILENT) {
            return Res.str(Rez.Strings.ProfileSilentInfo);
        } else if (profile == HapticProfile.SUBTLE) {
            return Res.str(Rez.Strings.ProfileSubtleInfo);
        } else if (profile == HapticProfile.BALANCED) {
            return Res.str(Rez.Strings.ProfileBalancedInfo);
        }
        return Res.str(Rez.Strings.ProfileFullInfo);
    }

    function milestoneName(interval as Number) as String {
        if (interval == 0) {
            return Res.str(Rez.Strings.MilestoneOff);
        }
        return Lang.format(Res.str(Rez.Strings.MilestoneEvery), [interval]);
    }
}

class SettingsMenuDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :dhikrText) {
            WatchUi.pushView(SettingsMenus.dhikrTextMenu(), new SettingChoiceDelegate(item, :dhikrText), WatchUi.SLIDE_LEFT);
        } else if (id == :vibration) {
            WatchUi.pushView(SettingsMenus.profileMenu(), new SettingChoiceDelegate(item, :vibration), WatchUi.SLIDE_LEFT);
        } else if (id == :milestones) {
            WatchUi.pushView(SettingsMenus.milestoneMenu(), new SettingChoiceDelegate(item, :milestones), WatchUi.SLIDE_LEFT);
        } else if (id == :preview) {
            WatchUi.pushView(SettingsMenus.previewMenu(), new PreviewDelegate(), WatchUi.SLIDE_LEFT);
        }
    }
}

// Applies a Dhikr text, vibration or milestone choice and updates the
// parent item's sub-label; shows "Not saved" there if storing it failed.
class SettingChoiceDelegate extends WatchUi.Menu2InputDelegate {
    private var _parentItem as MenuItem;
    private var _setting as Symbol;

    function initialize(parentItem as MenuItem, setting as Symbol) {
        Menu2InputDelegate.initialize();
        _parentItem = parentItem;
        _setting = setting;
    }

    function onSelect(item as MenuItem) as Void {
        var value = item.getId();
        if (!(value instanceof Number)) {
            return;
        }
        var settings = getApp().getSettings();
        var saved;
        var label;
        if (_setting == :dhikrText) {
            saved = settings.setDhikrText(value as Number);
            label = SettingsMenus.dhikrTextName(settings.getDhikrText());
        } else if (_setting == :vibration) {
            saved = settings.setHapticProfile(value as Number);
            label = SettingsMenus.profileName(settings.getHapticProfile());
        } else {
            saved = settings.setMilestoneInterval(value as Number);
            label = SettingsMenus.milestoneName(settings.getMilestoneInterval());
        }
        _parentItem.setSubLabel(saved ? label : Res.str(Rez.Strings.NotSavedLabel));
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
    }
}

// Plays the chosen pattern so it can be felt; stays on the list.
class PreviewDelegate extends WatchUi.Menu2InputDelegate {

    function initialize() {
        Menu2InputDelegate.initialize();
    }

    function onSelect(item as MenuItem) as Void {
        var event = item.getId();
        if (event instanceof Number) {
            getApp().getHaptics().preview(event as Number);
        }
    }
}
