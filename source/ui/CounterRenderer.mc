import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Drawing shared by the Quick Count, Salah Tasbeeh and completion screens
// (design reference: docs/design/quick-count-reference.png). Vertical
// positions are percentages of the screen height.
module CounterRenderer {
    const Y_ICON = 16;
    const Y_TITLE = 27;
    const Y_PILL = 37;
    const Y_COUNT = 48;
    const Y_COUNT_WITH_PILL = 55;
    const Y_GOAL = 70;
    const Y_CHIP = 82;
    const Y_STAGE_DOTS = 91;

    function ringThickness(m as LayoutMetrics) as Number {
        return NumberUtils.maxOf(4, m.pctWidth(4));
    }

    function ringRadius(m as LayoutMetrics) as Number {
        return NumberUtils.minOf(m.centerX, m.centerY) - ringThickness(m) / 2 - 2;
    }

    function ringInnerRadius(m as LayoutMetrics) as Number {
        return ringRadius(m) - ringThickness(m) / 2;
    }

    function drawRing(dc as Dc, m as LayoutMetrics, fraction as Float, color as ColorType) as Void {
        DrawingUtils.drawProgressRing(dc, m.centerX, m.centerY, ringRadius(m), ringThickness(m), fraction, color, Theme.COLOR_TRACK);
    }

    // Dome icon above a gold title flanked by short rules.
    function drawHeader(dc as Dc, m as LayoutMetrics, dome as BitmapResource, title as String) as Void {
        var iconY = m.pctHeight(Y_ICON);
        dc.drawBitmap(m.centerX - dome.getWidth() / 2, iconY - dome.getHeight() / 2, dome);

        var titleY = m.pctHeight(Y_TITLE);
        dc.setColor(Theme.COLOR_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, titleY, Theme.FONT_CAPTION, title, Theme.JUSTIFY_CENTER);

        var halfTitle = dc.getTextWidthInPixels(title, Theme.FONT_CAPTION) / 2;
        var gap = m.pctWidth(3);
        var rule = m.pctWidth(9);
        dc.setPenWidth(1);
        dc.drawLine(m.centerX - halfTitle - gap - rule, titleY, m.centerX - halfTitle - gap, titleY);
        dc.drawLine(m.centerX + halfTitle + gap, titleY, m.centerX + halfTitle + gap + rule, titleY);
    }

    // Dhikr name in a filled dark-green pill with an emerald outline.
    function drawPill(dc as Dc, m as LayoutMetrics, text as String, dimmed as Boolean) as Void {
        var y = m.pctHeight(Y_PILL);
        var maxW = 2 * DrawingUtils.chordHalfWidth(ringInnerRadius(m), y - m.centerY) - m.pctWidth(6);
        var font = DrawingUtils.pickFittingFont(dc, text,
            [Theme.FONT_ITEM_NEIGHBOUR, Theme.FONT_CAPTION] as Array<FontType>, maxW - m.pctWidth(8));
        var w = NumberUtils.minOf(maxW, dc.getTextWidthInPixels(text, font) + m.pctWidth(8));
        var h = dc.getFontHeight(font) + m.pctHeight(1);
        var x = m.centerX - w / 2;
        dc.setColor(dimmed ? Theme.COLOR_BACKGROUND : Theme.COLOR_PILL_FILL, Graphics.COLOR_TRANSPARENT);
        dc.fillRoundedRectangle(x, y - h / 2, w, h, h / 2);
        dc.setPenWidth(2);
        dc.setColor(dimmed ? Theme.COLOR_TEXT_MUTED : Theme.COLOR_EMERALD, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x, y - h / 2, w, h, h / 2);
        dc.setPenWidth(1);
        dc.setColor(dimmed ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, y, font, text, Theme.JUSTIFY_CENTER);
    }

    // The large count: plain digits (number fonts may lack a comma).
    function drawCount(dc as Dc, m as LayoutMetrics, yPercent as Number, value as Number, fonts as Array<FontType>, color as ColorType) as Void {
        var text = value.toString();
        var font = DrawingUtils.pickFittingFont(dc, text, fonts, m.pctWidth(62));
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.pctHeight(yPercent), font, text, Theme.JUSTIFY_CENTER);
    }

    // "of 33": the word small, the number larger, centred together.
    function drawGoal(dc as Dc, m as LayoutMetrics, ofWord as String, target as Number, color as ColorType) as Void {
        var y = m.pctHeight(Y_GOAL);
        var word = ofWord + " ";
        var number = NumberUtils.formatThousands(target);
        var wordW = dc.getTextWidthInPixels(word, Theme.FONT_ITEM_NEIGHBOUR);
        var numberW = dc.getTextWidthInPixels(number, Theme.FONT_ITEM_SELECTED);
        var left = m.centerX - (wordW + numberW) / 2;
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(left, y, Theme.FONT_ITEM_NEIGHBOUR, word, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
        dc.drawText(left + wordW, y, Theme.FONT_ITEM_SELECTED, number, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // Plain caption on the goal line (e.g. "NO TARGET").
    function drawGoalCaption(dc as Dc, m as LayoutMetrics, text as String, color as ColorType) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.pctHeight(Y_GOAL), Theme.FONT_CAPTION, text, Theme.JUSTIFY_CENTER);
    }

    // Rounded outline chip with a small target icon and uppercase text.
    // If the text is too wide for the space inside the ring, the icon is
    // dropped and the padding tightened so the text always stays inside.
    function drawChip(dc as Dc, m as LayoutMetrics, text as String, outline as ColorType, textColor as ColorType) as Void {
        var y = m.pctHeight(Y_CHIP);
        var maxW = 2 * DrawingUtils.chordHalfWidth(ringInnerRadius(m), y - m.centerY) - m.pctWidth(4);
        var iconR = NumberUtils.maxOf(4, m.pctWidth(2));
        var padX = m.pctWidth(3);
        var spacing = m.pctWidth(2);
        var font = Theme.FONT_CAPTION;
        var textW = dc.getTextWidthInPixels(text, font);
        var withIcon = (padX * 2 + iconR * 2 + spacing + textW) <= maxW;
        if (!withIcon) {
            padX = m.pctWidth(2);
        }
        var contentW = withIcon ? (iconR * 2 + spacing + textW) : textW;
        var chipW = NumberUtils.minOf(maxW, padX * 2 + contentW);
        var chipH = dc.getFontHeight(font) + m.pctHeight(2);
        var x = m.centerX - chipW / 2;

        dc.setPenWidth(2);
        dc.setColor(outline, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(x, y - chipH / 2, chipW, chipH, chipH / 2);
        var textX = m.centerX - contentW / 2;
        if (withIcon) {
            var iconX = textX + iconR;
            dc.drawCircle(iconX, y, iconR);
            dc.fillCircle(iconX, y, NumberUtils.maxOf(1, iconR / 2));
            textX += iconR * 2 + spacing;
        }
        dc.setPenWidth(1);

        dc.setColor(textColor, Graphics.COLOR_TRANSPARENT);
        dc.drawText(textX, y, font, text, Graphics.TEXT_JUSTIFY_LEFT | Graphics.TEXT_JUSTIFY_VCENTER);
    }

    // One dot per stage: filled emerald when done, white ring for the current
    // stage, grey for stages still to come.
    function drawStageDots(dc as Dc, m as LayoutMetrics, total as Number, current as Number, dimmed as Boolean) as Void {
        var y = m.pctHeight(Y_STAGE_DOTS);
        var r = NumberUtils.maxOf(3, m.pctWidth(1) + 1);
        var spacing = r * 4;
        var left = m.centerX - (total - 1) * spacing / 2;
        dc.setPenWidth(2);
        for (var i = 0; i < total; i++) {
            var x = left + i * spacing;
            if (i < current) {
                dc.setColor(dimmed ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_EMERALD, Graphics.COLOR_TRANSPARENT);
                dc.fillCircle(x, y, r);
            } else if (i == current) {
                dc.setColor(dimmed ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
                dc.drawCircle(x, y, r);
            } else {
                dc.setColor(Theme.COLOR_TEXT_MUTED, Graphics.COLOR_TRANSPARENT);
                dc.drawCircle(x, y, r);
            }
        }
        dc.setPenWidth(1);
    }

    function numberFonts() as Array<FontType> {
        return [Graphics.FONT_NUMBER_THAI_HOT, Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM] as Array<FontType>;
    }

    // Slightly smaller count fonts, used when the Dhikr pill takes space above.
    function numberFontsWithPill() as Array<FontType> {
        return [Graphics.FONT_NUMBER_HOT, Graphics.FONT_NUMBER_MEDIUM] as Array<FontType>;
    }
}
