# How these frames were measured

Captures are the app's own widget tree, written by `test/store_shots_test.dart` into
`store/captures` (Apple), `store/captures_play` (Play) and `store/captures_ipad` (iPad).
The Play frames and the tablet set were shot at branch head `d7c631e` on 2027-01-01 with
Flutter 3.50.3 (engine 9512202666); the App Store frames are still the previous run's
(run 53061506179, head 3d3c0d5).

The capture stamp is not written here and not written in `set_config`. The capture
workflow writes `store/captures/PROVENANCE.json` from its own environment and
`set_config.captures_stamp()` reads it; when the file is absent the render prints
UNVERIFIED, which is this tree's state until the next capture run.

## Geometry

| profile | canvas | capture window | card | scale (frame px per capture px) |
|---|---|---|---|---|
| Apple 6.7in | 1290x2796 | 1170x2900 | card top 660-1120, bottom per frame | 0.98974 (1158/1170) |
| Play 9:16 | 1080x1920 | 1080x1920 | top 540, bottom per frame | 0.7315 (790/1080) |
| iPad 12.9in | 2064x2752 | 2064x2752 | top 560-632, height 2080 | 0.7558 (1560/2064) |

`bottom` is a canvas y, not a capture row: `canvas_y = card_top + capture_row * scale`.
The Play scale was measured, not derived: the same frame rendered at offset 0 and offset
200 shifts 146 px, so 0.730 px per capture row, which is the 0.7315 above.

The tablet profile is the only one where the card is the whole capture: 1560 px of card
is 396 CSS px at 3.939, and 2080 px of card is all 2752 rows at 0.7558. So the tablet
frames have no offset and no solved bottom, and no row of the app is cut.

## Local renders and CI renders are not the same pixels

The Play and tablet frames in this tree were rendered on a lane's own machine from captures
shot on it; the App Store frames were rendered by CI. A lane measured the difference on its own
repo: two local renders of one config came back byte-identical to each other, and all twenty
frames differed from the ones CI had committed. "Byte-identical" is a statement about one
machine.

So when CI's capture run first renders this set, frames that were read and passed here may move.
That is not a regression - it is the same app through a different rasteriser - and the CI frames
are the ones that ship. The set should end up committed by the renderer that will also produce
the next set, or "byte-identical" means nothing across a push.

## The composer flag, and what it prevents

`shot()` passes `--run-all-compositor-stages-before-draw`. It is load-bearing, not tidiness:
`--virtual-time-budget` takes the picture when virtual time expires, which does not wait for a
compositor paint, and a layer that has not painted is simply absent from the picture. On
2027-01-01 the third render of the Play set put 80,511 unpainted pixels of black across the
bottom-right of `google-play/en/07` (y 1779-1919) while the other two renders of the same config
agreed with each other. A black block is the visible version; the same fault dropping a text layer
is a frame missing a line, which reads as a legitimate crop and ships. With the flag the whole Play
set re-rendered byte-identical to the renders that agreed, 16 of 16.

## The boxes choose the cut; the eye at 1:1 judges the frame

Two different questions, and only one of them can be scripted. The RenderBox rects choose where
a cut goes - the 14 px spacer above the notes field, the gap above each language's last tile, the
space under the add button all came from them. They cannot judge a finished frame: a box's rect
includes its padding, so "the cut is inside a box" is not "the cut is through ink", and a check
built on it flags 15 of 16 correct Play frames. A check that fails correct work gets switched off,
which is worse than no check. The verdict on a finished frame is the 1:1 read of its bottom edge.

## Method

1. Delete the capture dirs, run the widget test at all three sizes, keep the captures out
   of the tree (they are build output; the frames are what ships).
2. Find the gaps from the widget tree, not from the pixels. The capture test writes a `box:`
   line for every RenderBox with its global rect, so a gap between two widgets is a gap and the
   inside of a filled field is not. A contrast threshold cannot tell a field's #EFEFEF from the
   #F6F3F0 page and offered a cut through the middle of the notes box on Play 01.
3. Cut at a row inside a gap, leaving the gap's paper under the last content row, and map
   the cut back to a canvas y.
4. Render, measure the dead band on the composed png, then read the frame in both
   languages at 1:1 across the bottom edge.

## How much of the set has been read

**46 of 58 frames read** on 2027-01-01: 24 clean at 1:1 across the bottom edge, 12 clean on a
220 px band, 2 tablet frames on a band, 8 sliced (all App Store: 05 both languages, 06 en,
07 both, 08 ar, 09 both). 12 tablet frames unread. This number changes
only when a frame is read and READS.md gains its line; it is not a summary written at the end.
A set at 18 of 58 is not a finished set.

## The set: 58 graphics

20 App Store, 16 Play (eight per language), 14 iPad, 2 feature, 2 header, 2 search-ads,
2 icons. Dead band per frame, measured on the committed png: worst is `app-store/ar/03`
at 17.3%, then `app-store/en/03` at 17.2%; every Play frame is between 0% and 10.4% and
every tablet frame is 2.4-3.2%.

## The Play bottoms solved this run

- `google-play/03` (records) 1813 both languages: the card ends in the gap under the list
  (capture rows 1696-1744), above the add button. The old 1905/1906 put the edge on the
  nav bar's first inked row, so the bar was sliced in both languages.
- `google-play/08` (school chapter, new) 1917 both languages: the eighth frame the set
  was missing. The calculator page it replaces cannot pass the band rule at any crop -
  content ends at capture row 1328 (en) and 1253 (ar) of 1920, 30.8% and 34.7% of the
  canvas empty - so it returns only with app content under the result.
