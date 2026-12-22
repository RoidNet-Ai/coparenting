# How these frames were measured

Captures are the app's own widget tree at phone size, written by
`test/store_shots_test.dart` into `store/captures` (Apple) and
`store/captures_play` (Play). This set was shot from
**15d0ad399bc01c324a0a173ac357e0543f72327e**, on f6d64a4.

## Geometry

| | canvas | card top | scale (device px per capture px) |
|---|---|---|---|
| Apple 6.7in | 1290x2796 | 660 | 0.98974 (1158/1170) |
| Play 9:16 | 1080x1920 | 540 | 0.9078 measured |

`bottom` is a canvas y, not a capture row: `canvas_y = card_top + capture_row *
scale`. Put it inside a gap.

## Method

1. Delete both capture dirs, run the widget test, commit the captures alone.
2. Find the gaps on the capture: rows where every sampled pixel is the page
   background. A card edge is not a gap; a shadow or a hairline divider closes
   one.
3. Render, map the card's bottom edge back to a capture row, confirm it is in a
   gap.
4. Look at every frame in both languages.

A frame is evidence, a layout test is a shape check, and neither substitutes for
the other.

## The set

Apple, four frames: home 2360/2360, statement 2648/2589, entry 2316/2324,
chapter 2565/2491.

Play, four frames: entry 1720/1724, chapter 1732/1844, records 1615/1615, total
1495/1427.

## The statement frame is back

It was held out of the previous set because its paragraph named two payments and
printed a total that included the $45 pot, unnamed. cb4c480 names the pot,
8f60a1a handles a month with no pot, and f6d64a4 stops a side that paid nothing
from being a term. The sentence on this frame reads "You paid $395, the other
parent paid $30, and $45 in the shared pot: $470 of shared costs", which adds up.

## What is missing, and why

Apple carries no records, profile or tools frame. None of the three has a
full-width gap inside the rows an Apple canvas can show: their last reachable
gaps leave a card between 19 and 42 percent of the canvas tall, with the next gap
past row 2400. Play's window reaches real gaps on records and total, so those two
are Play-only.

Play carries no home frame for the same reason in reverse: at 9:16 the home
screen's grid card runs to the bottom edge, and the last gap above it leaves a
card a third of the canvas tall.

Two Play captions are written against the crop rather than the screen: the
records frame reaches no entry row, so it counts what it shows (eleven entries
and the total), and the total frame's sum sits below the window, so its caption
does not promise a sum.
