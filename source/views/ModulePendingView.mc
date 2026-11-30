import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// DEVELOPMENT SCAFFOLDING. Stands in for modules not yet built so navigation
// can be verified end to end. Each destination is replaced by its real screen
// in the phase shown; this view and its strings are deleted by Phase 8.
class ModulePendingView extends WatchUi.View {
    private var _title as String;
    private var _message as String;
    private var _hint as String;

    function initialize(title as String, phase as Number) {
        View.initialize();
        _title = title;
        _message = Lang.format(WatchUi.loadResource(Rez.Strings.PendingMessage) as String, [phase]);
        _hint = WatchUi.loadResource(Rez.Strings.BackHint) as String;
    }

    function onUpdate(dc as Dc) as Void {
        var m = new LayoutMetrics(dc);
        dc.setColor(Theme.COLOR_TEXT, Theme.COLOR_BACKGROUND);
        dc.clear();

        var titleFont = DrawingUtils.pickFittingFont(dc, _title,
            [Theme.FONT_HEADING, Theme.FONT_ITEM] as Array<FontType>, m.pctWidth(80));
        dc.setColor(Theme.COLOR_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.centerY - m.pctHeight(12), titleFont, _title, Theme.JUSTIFY_CENTER);

        dc.setPenWidth(2);
        dc.setColor(Theme.COLOR_EMERALD, Graphics.COLOR_TRANSPARENT);
        dc.drawLine(m.centerX - m.pctWidth(15), m.centerY, m.centerX + m.pctWidth(15), m.centerY);
        dc.setPenWidth(1);

        dc.setColor(Theme.COLOR_TEXT_SECONDARY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.centerY + m.pctHeight(10), Theme.FONT_ITEM, _message, Theme.JUSTIFY_CENTER);

        dc.setColor(Theme.COLOR_TEXT_MUTED, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.pctHeight(80), Theme.FONT_CAPTION, _hint, Theme.JUSTIFY_CENTER);
    }
}
