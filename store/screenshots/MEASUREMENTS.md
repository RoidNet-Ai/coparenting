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

That difference decides what a read of each profile is judging:

- **Apple and Play**: the frame is a card built around a taller capture, so its bottom edge is
  a line this set chooses and a bad line slices a row. The read is 1:1 across that edge.
- **Tablet**: the card is the capture, so there is no edge to choose and nothing can be
  sliced by a crop. The read there is the whole frame for the top and the composition, plus
  the bottom band at 1:1 only to say what the app's own last screen row does. A tablet frame
  judged for its edge would be judging the app, not the set.

So "read" means the same thing in all three profiles - the frame was looked at, at the scale
its own construction makes meaningful - and it does not mean the same measurement.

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

**50 of 50 screenshot frames read** on 2027-01-01: 20 App Store, 16 Play, 14 tablet. Every
one has a line in `READS.md`. The set is 58 graphics; the other 8 are the six feature/graphic
sheets and the two icons, drawn rather than captured, and a read does not apply to them. This
number changes only when a frame is read and READS.md gains its line; it is not a summary
written at the end.

Of the 50: 44 read clean (whole last row, surface closing under it), 6 tablet frames recorded
as continuing because the app's own screen ends on content that runs past its bottom row -
03, 06 and 07 in both languages. Nothing in the set is sliced by a crop now. Eight App Store
frames were sliced on their first read (05 both languages, 06 en, 07 both, 08 ar, 09 both)
and all eight were re-cut and re-read clean; app-store/en/08 needed a second cut after the
first was measured against the tile's own border.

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

## The App Store re-cuts, and what a re-render proves

Five App Store frames carry a per-frame bottom now (records, profile, library,
chapter_schedule, chapter_handover); the other five still end on the profile's shared line.
Each was moved by finding, in a probe render made with the bottom pushed far below the card,
the last full-width border above the card's edge and the next tile's top border, then placing
the cut in the paper between them. The probe is how `app-store/en/08` was caught: at 2565 the
tile's bottom border sat at 2585, 20 px below the cut, so the tile ran open into the card's
edge - a frame that reads as finished until it is measured.

Re-rendering the whole Apple profile after the last cut changed exactly one file of twenty:
`app-store/en/08`. The other nineteen came back byte-identical to the previous local render.
That is the same machine, so it says nothing about CI - but it does mean the difference
between the two renders is the cut and not the renderer.
