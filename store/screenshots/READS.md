# Frame reads

One line per committed frame: path, reader, date, the bands read, a verdict, and the
reason where the verdict is not clean. A frame with no line here is UNREAD, not passed.

Verdicts: **clean** (both bands whole: the card's first row of text is whole and its last
row is whole with the surface closing), **continuing** (both bands whole, the surface
running past the bottom edge - a legitimate end, rule 15), **sliced** (a row, glyph or
control with its bottom or top taken off - a defect), **unread**.

Coverage on this date: phone frames were read at 1:1 - the card's own width, native
pixels, 60 px above the bottom edge and the edge itself. Tablet frames were read as a
whole frame at 0.3x plus a 1:1 strip across the card top and the tab bar. Nothing here
claims a whole-frame 1:1 read.

| frame | reader | date | read | verdict | note |
|---|---|---|---|---|---|
| google-play/ar/03.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | edge crosses nothing; add button whole above it, 35px paper under |
| google-play/en/03.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | same shape in English; "Handover Friday" whole well above the edge |
| google-play/ar/08.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | "مسح التقدم" whole with its descenders, paper under it |
| google-play/en/08.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | "Mark all done" whole, button border complete, paper under it |
| google-play/ar/01.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | re-cut to 1758; switch row whole with paper under it, the notes field is out of the frame |
| google-play/en/01.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | re-cut to 1758; the settled row whole, toggle whole, paper under it |
| google-play/ar/02.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | re-cut to 1879; last tile whole, card closes in paper |
| google-play/en/02.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | re-cut to 1791; the keep-a-monthly-total tile whole, card closes in paper |
| google-play/ar/04.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | re-cut to 1791; add button whole with paper under it, card continues past the edge |
| google-play/en/04.png | Instinct Agent | 2027-01-01 | bottom 60px at 1:1 | clean | re-cut to 1791; add button whole with paper under it, card continues past the edge |
| google-play/ar/05.png | Instinct Agent | 2027-01-01 | bottom 220px band | clean | last row whole, card closes in paper |
| google-play/en/05.png | Instinct Agent | 2027-01-01 | bottom 220px band | clean | last row whole, card closes in paper |
| google-play/ar/06.png | Instinct Agent | 2027-01-01 | bottom 220px band | clean | last row whole, card closes in paper |
| google-play/en/06.png | Instinct Agent | 2027-01-01 | bottom 220px band | clean | last row whole, card closes in paper |
| google-play/ar/07.png | Instinct Agent | 2027-01-01 | bottom 220px band | clean | progress row "6 من 9 خطوات" whole, card closes below it |
| google-play/en/07.png | Instinct Agent | 2027-01-01 | bottom 220px band | clean | card closes in paper, nothing at the edge |
| app-store/en/01.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | sum line whole in two lines, card closes in paper |
| app-store/ar/01.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | sum line whole, digits in order, card closes in paper |
| app-store/en/02.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | last record row and its Settled chip whole, card closes |
| app-store/ar/02.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | last record row and its chip whole, card closes |
| app-store/en/03.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | Settled row and toggle whole, paper under |
| app-store/ar/03.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | the settled row and toggle whole, paper under |
| app-store/en/04.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | bottom edge crosses paper under the last tile |
| app-store/ar/04.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | bottom edge crosses paper under the last tile |
| app-store/en/05.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | sliced | 10 Dec 2026 - Shared is cut by the card's bottom edge |
| app-store/ar/05.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | sliced | the date line under the last record is cut by the edge |
| app-store/en/06.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | sliced | 08:40 to 15:15 is cut by the card's bottom edge |
| app-store/ar/06.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | row above closes on a divider, card closes in paper |
| app-store/en/07.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | sliced | a line of text is cut to its top pixels by the edge |
| app-store/ar/07.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | sliced | the sentence under the chapter header is cut by the edge |
| app-store/en/08.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | last tile whole with its chevron, card closes |
| app-store/ar/08.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | sliced | a line of text is cut to its top pixels by the edge |
| app-store/en/09.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | sliced | Mark all done is cut through its bottom edge |
| app-store/ar/09.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | sliced | the select-all button is cut through its bottom edge |
| app-store/en/10.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | Save a backup button whole with its border, card closes |
| app-store/ar/10.png | Instinct Agent | 2027-01-01 | bottom 150px at 1:1 | clean | the restore row whole, card closes |
| app-store-ipad/en/02.png | Instinct Agent | 2027-01-01 | bottom 330px at 0.64x | clean | card closes in paper, no crop at the bottom |
| app-store-ipad/ar/02.png | Instinct Agent | 2027-01-01 | bottom 330px at 0.64x | clean | card closes in paper, no crop at the bottom |
| app-store-ipad/en/01.png | Instinct Agent | 2027-01-01 | whole frame 0.3x | clean | card is the screen: sum line, add button and tab bar all whole |
| app-store-ipad/ar/05.png | Instinct Agent | 2027-01-01 | card top + tab bar, 1:1 | clean | badge "11 سجل" whole at the card top, tab labels whole at the bottom |

Counts: 58 graphics, 46 read, 8 sliced, 12 unread.

The eight sliced frames are all in the App Store set: 05 both languages (the date line
under the last record), 06 English, 07 both languages, 08 Arabic, 09 both languages (a
button cut through its bottom edge). They are the previous lane's bottoms, re-rendered
here and read for the first time. Each needs its cut moved into the gap above the line
or control it slices, by the widget-box method the Play set got.

The six that were sliced on the first pass (Play 01, 02 and 04 in both languages) are re-cut
and read clean at 1:1. The cuts were chosen from the widget boxes in the capture's own tree
dump - box: lines carrying each RenderBox's global rect - not from a contrast threshold,
because a threshold cannot tell a filled field from the page: it offered a cut through the
middle of the Arabic notes box on Play 01.

The 52 unread frames are the 20 App Store frames, 12 Play frames (01, 02, 04-07 in both
languages) and 12 tablet frames. They are rendered from real captures and pass every
scripted check - banner, size, count, near-duplicate, dead band - and none of that is a
read. The App Store frames are also still the previous run's render, so they are both
unread and older than the rest of the set.
