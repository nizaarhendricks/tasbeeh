# Religious content

Every religious text shown by the app is listed here with its source. The app shows wording, transliteration, a short English meaning and a suggested count only. It makes **no claims about rewards or virtues**, and adds no hadith text or attributions on screen.

**Status: pending review by a qualified person before release** (release checklist). The sources below were checked on sunnah.com during development (1 December 2026) unless marked otherwise; that check is not a substitute for scholarly review.

## Built-in Dhikr

| Id | Arabic (as rendered) | Transliteration | Meaning (app wording) | Suggested count | Source of wording and count | Checked |
|---|---|---|---|---|---|---|
| `subhanallah` | سُبْحَانَ اللَّهِ | SubhanAllah | Glory be to Allah | 33 | 33 after each prayer: Sahih Muslim 597; also Sahih al-Bukhari 843 | Yes |
| `alhamdulillah` | الْحَمْدُ لِلَّهِ | Alhamdulillah | All praise is for Allah | 33 | As above | Yes |
| `allahuakbar` | اللَّهُ أَكْبَرُ | Allahu Akbar | Allah is the Greatest | 33 | As above. Variant with 34: Sahih Muslim 596 (see below) | Yes |
| `astaghfirullah` | أَسْتَغْفِرُ اللَّهَ | Astaghfirullah | I seek forgiveness from Allah | 100 | Seeking forgiveness a hundred times a day: Sahih Muslim 2702. The hadith describes the practice; "Astaghfirullah" is the common short wording, to be confirmed by the reviewer | Yes (count) |
| `tahlil` | لَا إِلَٰهَ إِلَّا اللَّهُ | La ilaha illallah | There is no god but Allah | 100 | Wording: Qur'an 47:19. Count of 100 is an app default, not a cited practice | No |
| `tasbihhamd` | سُبْحَانَ اللَّهِ وَبِحَمْدِهِ | SubhanAllahi wa bihamdihi | Glory be to Allah, and praise be to Him | 100 | Wording and count: Sahih al-Bukhari 6405 | Yes |
| `salawat` | اللَّهُمَّ صَلِّ عَلَىٰ مُحَمَّدٍ | Allahumma salli ala Muhammad | O Allah, send blessings upon Muhammad | 100 | Instruction: Qur'an 33:56. Wording: opening of the Salat Ibrahimiyya (e.g. Sahih al-Bukhari 3370). Count of 100 is an app default | No |

Salah Tasbeeh uses the first three entries, 33 each (Sahih Muslim 597).

## Notes for the reviewer

- **Arabic rendering:** pre-rendered images (`resources/drawables/arabic_*.png`) made with Noto Naskh Arabic (SIL Open Font License, `docs/fonts/`) and proper Arabic shaping, by `scripts/render_arabic.py`. Check the vowel marks on the physical watch, especially the shadda and kasra in صَلِّ and the dagger alif in إِلَٰهَ and عَلَىٰ.
- **Meanings** are short renderings chosen to fit the watch screen, informed by common English translations. Please confirm or replace.
- **Counts** of 100 for `tahlil` and `salawat` are app defaults; users can change every target.
- **Alternative sequence:** Sahih Muslim 596 gives SubhanAllah 33, Alhamdulillah 33 and Allahu Akbar 34. Listed in `docs/ROADMAP.md` as an optional future setting; the default stays 33/33/33.

## Custom Dhikr

Up to three custom entries (D6) come from the user's own phone settings. They show the name as typed, with no Arabic and no meaning; the app does not validate their content.

## Review record

| Date | Reviewer | Result |
|---|---|---|
| 1 Dec 2026 | Developer (not a scholarly review) | Arabic rendering legible on the watch; wording unchanged |
| — | Qualified reviewer | Pending — required before release |
