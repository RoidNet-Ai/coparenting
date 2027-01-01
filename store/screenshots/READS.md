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
| app-store-ipad/en/01.png | Instinct Agent | 2027-01-01 | whole frame 0.3x | clean | card is the screen: sum line, add button and tab bar all whole |
| app-store-ipad/ar/05.png | Instinct Agent | 2027-01-01 | card top + tab bar, 1:1 | clean | badge "11 سجل" whole at the card top, tab labels whole at the bottom |

Counts: 58 graphics, 6 read, 0 sliced, 52 unread.

The 52 unread frames are the 20 App Store frames, 12 Play frames (01, 02, 04-07 in both
languages) and 12 tablet frames. They are rendered from real captures and pass every
scripted check - banner, size, count, near-duplicate, dead band - and none of that is a
read. The App Store frames are also still the previous run's render, so they are both
unread and older than the rest of the set.
