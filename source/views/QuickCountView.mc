import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Quick Count screen (design reference: docs/design/quick-count-reference.png).
//
//   dome icon            gold
//   — QUICK COUNT —      gold title with rules
//   [ DHIKR NAME ]       pill, shown once a Dhikr is chosen (Phase 5)
//   32                   the count, largest element
//   of 33                goal
//   ( o 1 REMAINING )    status chip: remaining / reached / beyond / not saved
//
// The ring shows progress to the target. Paused dims count, ring and chip.
class QuickCountView extends WatchUi.View {
    private var _service as CountingService;
    private var _metrics as LayoutMetrics? = null;
    private var _dome as BitmapResource;
    private var _title as String;
    private var _pausedTitle as String;
    private var _noTarget as String;
    private var _of as String;
    private var _remaining as String;
    private var _reached as String;
    private var _beyond as String;
    private var _notSaved as String;

    function initialize(service as CountingService) {
        View.initialize();
        _service = service;
        _dome = WatchUi.loadResource(Rez.Drawables.DomeIcon) as BitmapResource;
        _title = Res.str(Rez.Strings.MenuQuickCount).toUpper();
        _pausedTitle = Res.str(Rez.Strings.PausedTitle);
        _noTarget = Res.str(Rez.Strings.NoTarget).toUpper();
        _of = Res.str(Rez.Strings.OfLabel);
        _remaining = Res.str(Rez.Strings.ChipRemaining);
        _reached = Res.str(Rez.Strings.ChipReached);
        _beyond = Res.str(Rez.Strings.ChipBeyond);
        _notSaved = Res.str(Rez.Strings.ChipNotSaved);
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
        drawHeader(dc, m, paused);

        // Count: plain digits (number fonts may lack a comma), largest that fits.
        var countText = count.toString();
        var countFont = DrawingUtils.pickFittingFont(dc, countText,
            [Graphics.FONT_NUMBER_THAI_HOT, Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM] as Array<FontType>,
            m.pctWidth(62));
        dc.setColor(paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.pctHeight(48), countFont, countText, Theme.JUSTIFY_CENTER);

        // Goal line and status chip.
        var goalY = m.pctHeight(69);
        var chipY = m.pctHeight(82);
        if (target == 0) {
            dc.setColor(Theme.COLOR_TEXT_SECONDARY, Graphics.COLOR_TRANSPARENT);
            dc.drawText(m.centerX, goalY, Theme.FONT_CAPTION, _noTarget, Theme.JUSTIFY_CENTER);
        } else {
            drawGoal(dc, m, target, goalY, paused);
        }

        if (_service.isSaveFailing()) {
            drawChip(dc, m, chipY, _notSaved, Theme.COLOR_ERROR, Theme.COLOR_ERROR);
        } else if (target > 0) {
            var outline = paused ? Theme.COLOR_TEXT_MUTED : Theme.COLOR_EMERALD;
            var textColor = paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT;
            if (count < target) {
                drawChip(dc, m, chipY, Lang.format(_remaining, [NumberUtils.formatThousands(target - count)]), outline, textColor);
            } else if (count == target) {
                drawChip(dc, m, chipY, _reached, paused ? outline : Theme.COLOR_COMPLETE, paused ? textColor : Theme.COLOR_COMPLETE);
            } else {
                drawChip(dc, m, chipY, Lang.format(_beyond, [NumberUtils.formatThousands(count - target)]),
                    paused ? outline : Theme.COLOR_COMPLETE, textColor);
            }
        }
    }

    // Dome icon above a gold title flanked by short rules.
    private function drawHeader(dc as Dc, m as LayoutMetrics, paused as Boolean) as Void {
        var iconY = m.pctHeight(16);
        dc.drawBitmap(m.centerX - _dome.getWidth() / 2, iconY - _dome.getHeight() / 2, _dome);

        var title = paused ? _pausedTitle : _title;
        var titleY = m.pctHeight(27);
        dc.setColor(Theme.COLOR_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, titleY, Theme.FONT_CAPTION, title, Theme.JUSTIFY_CENTER);

        var halfTitle = dc.getTextWidthInPixels(title, Theme.FONT_CAPTION) / 2;
        var gap = m.pctWidth(3);
        var rule = m.pctWidth(9);
        dc.setPenWidth(1);
        dc.drawLine(m.centerX - halfTitle - gap - rule, titleY, m.centerX - halfTitle - gap, titleY);
        dc.drawLine(m.centerX + halfTitle + gap, titleY, m.centerX + halfTitle + gap + rule, titleY);
    }

    // "of 33": the word small, the number larger, centred together.
    private function drawGoal(dc as Dc, m as LayoutMetrics, target as Number, y as Number, paused as Boolean) as Void {
        var word = _of + " ";
        var number = NumberUtils.formatThousands(target);
        var wordFont = Theme.FONT_ITEM_NEIGHBOUR;
        var numberFont = Theme.FONT_ITEM_SELECTED;
        var wordW = dc.getTextWidthInPixels(word, wordFont);
        var numberW = dc.getTextWidthInPixels(number, numberFont);
        var left = m.centerX - (wordW + numberW) / 2;
        dc.setColor(paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, y, wordFont, word, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(left + wordW, y, numberFont, number, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Rounded outline chip with a small target icon and uppercase text.
    private function drawChip(dc as Dc, m as LayoutMetrics, y as Number, text as String, outline as ColorType, textColor as ColorType) as Void {
        var maxW = 2 * DrawingUtils.chordHalfWidth(ringInnerRadius(m), y - m.centerY) - m.pctWidth(4);
        var iconR = NumberUtils.maxOf(4, m.pctWidth(2));
        var padX = m.pctWidth(3);
        var spacing = m.pctWidth(2);
        var font = DrawingUtils.pickFittingFont(dc, text, [Theme.FONT_CAPTION] as Array<FontType>,
            maxW - 2 * padX - 2 * iconR - spacing);
        var textW = dc.getTextWidthInPixels(text, font);
        var chipW = NumberUtils.minOf(maxW, padX * 2 + iconR * 2 + spacing + textW);
        var chipH = dc.getFontHeight(font) + m.pctHeight(2);
        var x = m.centerX - chipW / 2;

        dc.setPenWidth(2);
        dc.setColor(outline, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x, y - chipH / 2, chipW, chipH, chipH / 2);

        var iconX = x + padX + iconR;
        dc.drawCircle(iconX, y, iconR);
        dc.fillCircle(iconX, y, NumberUtils.maxOf(1, iconR / 2));
        dc.setPenWidth(1);

        dc.setColor(textColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(iconX + iconR + spacing, y, font, text, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    private function ringThickness(m as LayoutMetrics) as Number {
        return NumberUtils.maxOf(4, m.pctWidth(4));
    }

    private function ringRadius(m as LayoutMetrics) as Number {
        return NumberUtils.minOf(m.centerX, m.centerY) - ringThickness(m) / 2 - 2;
    }

    private function ringInnerRadius(m as LayoutMetrics) as Number {
        return ringRadius(m) - ringThickness(m) / 2;
    }

    private function drawRing(dc as Dc, m as LayoutMetrics, count as Number, target as Number, paused as Boolean) as Void {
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
        DrawingUtils.drawProgressRing(dc, m.centerX, m.centerY, ringRadius(m), ringThickness(m), fraction, color, Theme.COLOR_TRACK);
    }
}
