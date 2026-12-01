import Toybox.Graphics;
import Toybox.Lang;

// Visual design system. Every colour is taken from the 64-colour MIP palette
// (each RGB channel is 0x00, 0x55, 0xAA or 0xFF) so it renders without
// dithering on the fenix 6 Pro. AMOLED refinements come in Phase 8.
module Theme {
    const COLOR_BACKGROUND     = 0x000000;
    const COLOR_TEXT           = 0xFFFFFF;
    const COLOR_TEXT_SECONDARY = 0xAAAAAA;
    const COLOR_TEXT_MUTED     = 0x555555;
    const COLOR_EMERALD        = 0x00AA55;  // primary accent, progress
    const COLOR_GOLD           = 0xFFAA00;  // secondary accent, titles
    const COLOR_COMPLETE       = 0x55FF55;  // completion state
    const COLOR_ERROR          = 0xFF5555;
    const COLOR_TRACK          = 0x555555;  // unfilled progress track
    const COLOR_PILL_FILL      = 0x005500;  // Dhikr name pill background

    // System fonts only, so text scales with each device's own font set.
    const FONT_CAPTION       = Graphics.FONT_XTINY;
    const FONT_ITEM          = Graphics.FONT_SMALL;
    const FONT_ITEM_SELECTED = Graphics.FONT_MEDIUM;
    const FONT_ITEM_NEIGHBOUR = Graphics.FONT_TINY;
    const FONT_HEADING       = Graphics.FONT_MEDIUM;

    const JUSTIFY_CENTER = Graphics.TEXT_JUSTIFY_CENTER | Graphics.TEXT_JUSTIFY_VCENTER;
}
