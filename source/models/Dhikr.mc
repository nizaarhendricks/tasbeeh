import Toybox.Lang;

// One Dhikr in the library. Built-in entries carry Arabic text as a
// pre-rendered bitmap; custom entries (from phone settings) have only a name.
class Dhikr {
    var id as String;
    var name as String;           // transliteration, e.g. "SubhanAllah"
    var meaning as String;        // English meaning; empty for custom entries
    var arabic as ResourceId?;    // bitmap for the library screen, null for custom entries
    var arabicCounter as ResourceId?;    // counter screen, white on black
    var arabicCounterDim as ResourceId?; // counter screen when paused
    var defaultTarget as Number;
    var isCustom as Boolean;

    function initialize(newId as String, newName as String, newMeaning as String, newArabic as ResourceId?,
            newArabicCounter as ResourceId?, newArabicCounterDim as ResourceId?, newDefaultTarget as Number, custom as Boolean) {
        id = newId;
        name = newName;
        meaning = newMeaning;
        arabic = newArabic;
        arabicCounter = newArabicCounter;
        arabicCounterDim = newArabicCounterDim;
        defaultTarget = newDefaultTarget;
        isCustom = custom;
    }
}

// The built-in entries. Wording, meanings and sources: docs/RELIGIOUS_CONTENT.md.
// Ids are stored in session records, so they must never change.
module DhikrCatalog {

    function presets() as Array<Dhikr> {
        return [
            new Dhikr("subhanallah", Res.str(Rez.Strings.PhraseSubhanAllah), Res.str(Rez.Strings.MeaningSubhanAllah),
                Rez.Drawables.ArabicSubhanallah, Rez.Drawables.ArabicCtSubhanallah, Rez.Drawables.ArabicCdSubhanallah,
                33, false),
            new Dhikr("alhamdulillah", Res.str(Rez.Strings.PhraseAlhamdulillah), Res.str(Rez.Strings.MeaningAlhamdulillah),
                Rez.Drawables.ArabicAlhamdulillah, Rez.Drawables.ArabicCtAlhamdulillah, Rez.Drawables.ArabicCdAlhamdulillah,
                33, false),
            new Dhikr("allahuakbar", Res.str(Rez.Strings.PhraseAllahuAkbar), Res.str(Rez.Strings.MeaningAllahuAkbar),
                Rez.Drawables.ArabicAllahuakbar, Rez.Drawables.ArabicCtAllahuakbar, Rez.Drawables.ArabicCdAllahuakbar,
                33, false),
            new Dhikr("astaghfirullah", Res.str(Rez.Strings.PhraseAstaghfirullah), Res.str(Rez.Strings.MeaningAstaghfirullah),
                Rez.Drawables.ArabicAstaghfirullah, Rez.Drawables.ArabicCtAstaghfirullah, Rez.Drawables.ArabicCdAstaghfirullah,
                100, false),
            new Dhikr("tahlil", Res.str(Rez.Strings.PhraseTahlil), Res.str(Rez.Strings.MeaningTahlil),
                Rez.Drawables.ArabicTahlil, Rez.Drawables.ArabicCtTahlil, Rez.Drawables.ArabicCdTahlil,
                100, false),
            new Dhikr("tasbihhamd", Res.str(Rez.Strings.PhraseTasbihHamd), Res.str(Rez.Strings.MeaningTasbihHamd),
                Rez.Drawables.ArabicTasbihhamd, Rez.Drawables.ArabicCtTasbihhamd, Rez.Drawables.ArabicCdTasbihhamd,
                100, false),
            new Dhikr("salawat", Res.str(Rez.Strings.PhraseSalawat), Res.str(Rez.Strings.MeaningSalawat),
                Rez.Drawables.ArabicSalawat, Rez.Drawables.ArabicCtSalawat, Rez.Drawables.ArabicCdSalawat,
                100, false)
        ] as Array<Dhikr>;
    }
}
