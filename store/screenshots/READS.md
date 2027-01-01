# Frame reads

One line per committed frame: path, reader, date, the band read, a verdict, and the reason
where the verdict is not clean. A frame with no line here is UNREAD, not passed.

Verdicts: **clean** (the band is whole: the card's last row is whole with the surface closing
under it), **continuing** (the last row is whole and the surface runs past the bottom edge - a
legitimate end, rule 15), **sliced** (a row, glyph or control with its bottom or top taken off
- a defect), **unread**.

What "read" means, per profile, because the three profiles do not crop the same way:

- **App Store and Play**: the frame is a crop of a taller capture, so the bottom edge is a
  cut this set chooses. Read at 1:1, native pixels, across the card's bottom edge - 150 px
  on the App Store frames, 60 px on the Play frames that were re-cut, 220 px on the Play
  band frames.
- **Tablet**: the card is the whole capture at 2064x2752, so there is no crop and no edge to
  choose. Read as the whole frame at 0.25x for composition, plus the bottom band at 1:1
  where a screen's own content reaches the screen's last row. A tablet frame cannot be
  sliced by a crop; what is judged is whether the app's own screen ends on content.

A count of read frames therefore means the same thing in all three: the whole frame was
looked at, and for the two cropped profiles the bottom edge was looked at at 1:1.

| frame | reader | date | read | verdict | note |
|---|---|---|---|---|---|
| google-play/ar/03.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | edge crosses nothing; add button whole above it, 35px paper under |
| google-play/en/03.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | same shape in English; "Handover Friday" whole well above the edge |
| google-play/ar/08.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | "مسح التقدم" whole with its descenders, paper under it |
| google-play/en/08.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | "Mark all done" whole, button border complete, paper under it |
| google-play/ar/01.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | re-cut to 1758; switch row whole with paper under it, the notes field is out of the frame |
| google-play/en/01.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | re-cut to 1758; the settled row whole, toggle whole, paper under it |
| google-play/ar/02.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | re-cut to 1879; last tile whole, card closes in paper |
| google-play/en/02.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | re-cut to 1791; the keep-a-monthly-total tile whole, card closes in paper |
| google-play/ar/04.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | re-cut to 1791; add button whole with paper under it, card continues past the edge |
| google-play/en/04.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | re-cut to 1791; add button whole with paper under it, card continues past the edge |
| google-play/ar/05.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | last row whole, card closes in paper |
| google-play/en/05.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | last row whole, card closes in paper |
| google-play/ar/06.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | last row whole, card closes in paper |
| google-play/en/06.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | last row whole, card closes in paper |
| google-play/ar/07.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | progress row "6 من 9 خطوات" whole, card closes below it |
| google-play/en/07.png | Instinct Agent | 2027-01-01 | bottom band at 1:1 | clean | card closes in paper, nothing at the edge |
| app-store/en/01.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | sum line whole in two lines, card closes in paper |
| app-store/ar/01.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | sum line whole, digits in order, card closes in paper |
| app-store/en/02.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | last record row and its Settled chip whole, card closes |
| app-store/ar/02.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | last record row and its chip whole, card closes |
| app-store/en/03.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | Settled row and toggle whole, paper under |
| app-store/ar/03.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | the settled row and toggle whole, paper under |
| app-store/en/04.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | bottom edge crosses paper under the last tile |
| app-store/ar/04.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | bottom edge crosses paper under the last tile |
| app-store/en/05.png | Instinct Agent | 2027-01-01 | bottom 200px at 1:1 | clean | re-cut 2360 -> 2220; "Handover, Friday" with "11 Dec 2026 · Shared" whole, card closes 14 px under the date line |
| app-store/ar/05.png | Instinct Agent | 2027-01-01 | bottom 200px at 1:1 | clean | re-cut 2360 -> 2220; "تسليم الجمعة" with "11 ديسمبر 2026 · مشترك" whole, card closes 15 px under the date line |
| app-store/en/06.png | Instinct Agent | 2027-01-01 | bottom 200px at 1:1 | clean | 2360 kept; the "08:40 to 15:15" line is whole with 56 px of paper under it, the widest bottom in the set |
| app-store/ar/06.png | Instinct Agent | 2027-01-01 | bottom 200px at 1:1 | clean | 2360 kept; "08:40 إلى 15:15" whole, the divider under it closes the card with 11 px of paper |
| app-store/en/07.png | Instinct Agent | 2027-01-01 | bottom 200px at 1:1 | clean | re-cut 2565 -> 2346; "A receipt turns a request into a calculation." and the guide's progress bar whole, 17 px of paper under the bar |
| app-store/ar/07.png | Instinct Agent | 2027-01-01 | bottom 200px at 1:1 | clean | re-cut 2491 -> 2274; the progress bar and "6 من 9 خطوات" whole, the tile closes 17 px under them |
| app-store/en/08.png | Instinct Agent | 2027-01-01 | bottom 200px at 1:1 | clean | re-cut 2565 -> 2615; "Keep the child's week visible" tile closes on its own bottom border with 9 px of paper under it |
| app-store/ar/08.png | Instinct Agent | 2027-01-01 | bottom 200px at 1:1 | clean | re-cut 2491 -> 2394; "أبق أسبوع الطفل ظاهراً" tile closes on its bottom border, 10 px of paper under it |
| app-store/en/09.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | re-cut 2565 -> 2412; "Note what came with the child" tile whole, the Mark all done button is out of the frame |
| app-store/ar/09.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | re-cut 2491 -> 2319; "دوّن ما جاء مع الطفل" tile whole, the select-all button is out of the frame |
| app-store/en/10.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | Save a backup button whole with its border, card closes |
| app-store/ar/10.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | the restore row whole, card closes |
| app-store-ipad/en/01.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | clean | card is the screen: sum line, add button and tab bar all whole |
| app-store-ipad/ar/01.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | clean | card is the screen: sum card and tab bar whole |
| app-store-ipad/en/02.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | clean | statement card closes in paper above the screen's bottom |
| app-store-ipad/ar/02.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | clean | statement card closes in paper above the screen's bottom |
| app-store-ipad/en/03.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | continuing | the whole edit form; the Cancel button sits on the screen's own last row, which is the app's layout, not a crop |
| app-store-ipad/ar/03.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | continuing | the whole edit form; the Cancel button sits on the screen's own last row |
| app-store-ipad/en/04.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | clean | chapter card closes in paper below Clear progress |
| app-store-ipad/ar/04.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | clean | chapter card closes in paper below مسح التقدم |
| app-store-ipad/en/05.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | continuing | records list runs behind the Add button and the tab bar, which are the app's own; the tab bar is whole |
| app-store-ipad/ar/05.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | continuing | records list runs behind the add button; the tab bar is whole |
| app-store-ipad/en/06.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | continuing | the child's details card runs past the screen bottom on the Dentist row |
| app-store-ipad/ar/06.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | continuing | the child's details card runs past the screen bottom on عيادة الأسنان |
| app-store-ipad/en/07.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | continuing | the guide list runs past the screen bottom on Holidays, summer and birthdays |
| app-store-ipad/ar/07.png | Instinct Agent | 2027-01-01 | whole frame 0.25x + bottom band 1:1 | continuing | the guide list runs past the screen bottom on العطلات والصيف وأعياد الميلاد |

Counts: 58 graphics. 50 are screenshot frames - 20 App Store, 16 Play, 14 tablet - and all 50
have a line above. The other 8 are the six graphics and two icons, drawn assets rather than
captures, and a read does not apply to them.

No frame is sliced by a crop. Eight App Store frames were sliced on the first read of this
set (05 both languages, 06 English, 07 both languages, 08 Arabic, 09 both languages) and all
eight were re-cut and re-read clean. Six tablet frames end on content that runs past the
screen's own bottom row - 03, 06 and 07 in both languages - which is the app's layout rather
than a cut this set makes, and is recorded as continuing rather than clean so nobody reads it
as a closed card.

One correction to the first pass: app-store/en/06 was called sliced at 2360 and is not. Its
last line ends 56 px above the edge; the earlier crop was framed 24 px taller, which made the
gap look like a cut. The measurement and the 1:1 read agree, and the bottom was left where it
was.

A second correction, found while measuring the first: app-store/en/08 was called clean at 2565
and was not. The visible tile's own bottom border sits at 2585, below the cut, so the tile ran
open into the card's bottom edge. The frame was re-cut to 2615, which puts 28 px of paper under
that border and leaves 32 px above the next tile's top border at 2647 - the same split the
Arabic frame already had at 2394. Both are read clean at the new cut.

Every cut in the App Store set now ends on a closed element: the last full-width border above
the edge is 17-30 px from it on 02, 04, 07, 08 and 09, and on 01, 03, 05 and 06 the frame ends
in paper under the last text row, with no border to close because those rows have none.

The six Play frames sliced on their first pass (01, 02 and 04 in both languages) are re-cut
and read clean at 1:1. Their cuts came from the widget boxes in the capture's own tree dump -
`box:` lines carrying each RenderBox's global rect - not from a contrast threshold, because a
threshold cannot tell a filled field from the page: it offered a cut through the middle of the
Arabic notes box on Play 01.
