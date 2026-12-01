import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Quick Count screen. The count dominates the centre; the ring shows progress
// to the target (or only a faint track when there is no target). Paused state
// dims the count and ring and replaces the title.
class QuickCountView extends WatchUi.View {
    private var _service as CountingService;
    private var _metrics as LayoutMetrics? = null;
    private var _title as String;
    private var _pausedTitle as String;
    private var _noTarget as String;
    private var _ofTarget as String;
    private var _toGo as String;
    private var _reached as String;
    private var _beyond as String;
    private var _notSaved as String;

    function initialize(service as CountingService) {
        View.initialize();
        _service = service;
        _title = Res.str(Rez.Strings.MenuQuickCount).toUpper();
        _pausedTitle = Res.str(Rez.Strings.PausedTitle);
        _noTarget = Res.str(Rez.Strings.NoTarget);
        _ofTarget = Res.str(Rez.Strings.OfTarget);
        _toGo = Res.str(Rez.Strings.ToGo);
        _reached = Res.str(Rez.Strings.TargetReached);
        _beyond = Res.str(Rez.Strings.BeyondTarget);
        _notSaved = Res.str(Rez.Strings.NotSaved);
    }

    function onLayout(dc as Dc) as Void {
        _metrics = new LayoutMetrics(dc);
    }

    function onShow() as Void {
        _service.onViewShown();
    }

    function onHide() as Void {
        _service.onViewHidden();
    }

    function onUpdate(dc as Dc) as Void {
        var m = _metrics;
        if (m == null) {
            m = new LayoutMetrics(dc);
            _metrics = m;
        }
        dc.setColor(Theme.COLOR_TEXT, Theme.COLOR_BACKGROUND);
        dc.clear();

        var session = _service.getSession();
        if (session == null) {
            return;
        }
        var paused = session.isPaused();
        var count = session.count;
        var target = session.target;

        drawRing(dc, m, count, target, paused);

        // Title
        dc.setColor(Theme.COLOR_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.pctHeight(24), Theme.FONT_CAPTION, paused ? _pausedTitle : _title, Theme.JUSTIFY_CENTER);

        // Count: plain digits, largest number font that fits.
        var countText = count.toString();
        var countFont = DrawingUtils.pickFittingFont(dc, countText,
            [Graphics.FONT_NUMBER_THAI_HOT, Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM] as Array<FontType>,
            m.pctWidth(62));
        dc.setColor(paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.centerY, countFont, countText, Theme.JUSTIFY_CENTER);

        // Target lines beneath the count.
        var lineY = m.centerY + dc.getFontHeight(countFont) / 2 + m.pctHeight(4);
        var secondY = lineY + dc.getFontHeight(Theme.FONT_ITEM_NEIGHBOUR);
        if (target == 0) {
            drawLine(dc, m, _noTarget, lineY, Theme.FONT_ITEM_NEIGHBOUR, Theme.COLOR_TEXT_SECONDARY);
        } else if (count < target) {
            drawLine(dc, m, Lang.format(_ofTarget, [NumberUtils.formatThousands(target)]), lineY,
                Theme.FONT_ITEM_NEIGHBOUR, Theme.COLOR_TEXT_SECONDARY);
            drawLine(dc, m, Lang.format(_toGo, [NumberUtils.formatThousands(target - count)]), secondY,
                Theme.FONT_CAPTION, Theme.COLOR_TEXT_MUTED);
        } else {
            drawLine(dc, m, _reached, lineY, Theme.FONT_ITEM_NEIGHBOUR, Theme.COLOR_COMPLETE);
            if (count > target) {
                drawLine(dc, m, Lang.format(_beyond, [NumberUtils.formatThousands(count - target)]), secondY,
                    Theme.FONT_CAPTION, Theme.COLOR_TEXT_MUTED);
            }
        }

        if (_service.isSaveFailing()) {
            drawLine(dc, m, _notSaved, m.pctHeight(86), Theme.FONT_CAPTION, Theme.COLOR_ERROR);
        }
    }

    private function drawRing(dc as Dc, m as LayoutMetrics, count as Number, target as Number, paused as Boolean) as Void {
        var thickness = NumberUtils.maxOf(4, m.pctWidth(4));
        var radius = NumberUtils.minOf(m.centerX, m.centerY) - thickness / 2 - 2;
        var fraction = 0.0;
        var color = Theme.COLOR_EMERALD;
        if (target > 0) {
            fraction = count.toFloat() / target.toFloat();
            if (count >= target) {
                color = Theme.COLOR_COMPLETE;
            }
        }
        if (paused) {
            color = Theme.COLOR_TEXT_SECONDARY;
        }
        DrawingUtils.drawProgressRing(dc, m.centerX, m.centerY, radius, thickness, fraction, color, Theme.COLOR_TRACK);
    }

    private function drawLine(dc as Dc, m as LayoutMetrics, text as String, y as Number, font as FontType, color as ColorType) as Void {
        var maxW = 2 * m.halfWidthAt(y) - m.pctWidth(14);
        var fitted = DrawingUtils.pickFittingFont(dc, text, [font, Theme.FONT_CAPTION] as Array<FontType>, maxW);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, y, fitted, text, Theme.JUSTIFY_CENTER);
    }
}
