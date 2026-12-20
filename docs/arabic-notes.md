# Arabic notes

The Arabic lives in `assets/content.json`, beside its English.

## Changed

Wrong name (1): the app has two different actions - "Add the swap entry" (a
change to the schedule) and "Add the handover entry" (the handoff at the door) -
and both were `أضف قيد التسليم`. One label, two actions, in an app whose whole
point is that a swap and a handover are different events with different records.
The swap entry now reads `أضف قيد التبديل`; the handover keeps `التسليم`.

## Checked and left alone

`اجمع الشهر` for "Total the month" is tight, but the fix would lengthen an
action label in a list of them, and the meaning is not wrong. Left for a layout
decision rather than a meaning one.

## How much was looked at

78 pairs were extracted into the review set, out of 548 Arabic strings in this
repo - about 14%. The pair set was checked by rule and the strings that failed
were read against their English; those are the ones above. The rest was not read
by a reader.
