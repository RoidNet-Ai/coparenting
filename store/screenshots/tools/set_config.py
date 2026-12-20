# -*- coding: utf-8 -*-
"""The Co-Parent store set, frame by frame.

Every frame is a real capture from store/captures (Apple) or
store/captures_play (Play), written by the app's own widget test
(test/store_shots_test.dart). Nothing here draws an app screen.

`offset` moves the capture up inside the card, in capture pixels. Every number
below is measured on this app's own captures, never copied from another app's
set. The method is in store/screenshots/MEASUREMENTS.md.

Re-shot from 7cad987, where the calendar moved above the money. The home screen
now opens on the month grid, and the who-owes-whom card sits below the fold, so
the money is its own frame: the statement page the card opens. Both stores carry
it.
"""

APP = {
    "name_en": "Co-Parent Calendar & Costs",
    "name_ar": "تقويم الحضانة والمصاريف",
    "palette": dict(primary="#4A5D7E", paper="#F6F3F0", accent="#B4703F", ink="#1A1817"),
    "motif": "calendar",
    "captures_dir": "store/captures",
    "captures_dir_play": "store/captures_play",
    "captures_commit": "1b496e00dafbf89ca58dc82b2d77433265093b19",
    "phone_bottom": True,
}

# capture, offset (en, ar), caption en, caption ar, height, bottom (en, ar)
APPLE = [
    # The month: the grid, the legend, and the month's sum line under it.
    ("home", (0, 0),
     "The month at a glance, and what it costs",
     "الشهر في لمحة، وما يكلفه",
     None, (2360, 2360)),
    # HELD: the statement frame. Its paragraph says "$395 ... $30: $470 of
    # shared costs" and 395 + 30 is 425; the rest is the $45 pot, unnamed. It
    # goes back in when the copy names the pot. The capture is already shot, so
    # restoring it is one entry and one render, not a re-shoot.
    # One shared cost, open: the dentist's filling, paid by the other parent.
    ("entry", (0, 0),
     "What it was, who paid, and if it is settled",
     "ما كانت، ومن دفع، وهل تمت التسوية",
     None, (2305, 2313)),
    # The money chapter, first rule open.
    ("chapter", (0, 0),
     "The rules behind the money",
     "القواعد التي تحكم المصاريف",
     None, (2565, 2491)),
]

PLAY = [
    # The grid, in the 9:16 window.
    ("home", (0, 0),
     "The month at a glance",
     "الشهر في لمحة",
     None, (1893, 1893)),
    # The money, as far as the shorter window reaches: the two totals and the
    # balance, before the paragraph runs on.
    ("statement", (0, 0),
     "Who owes whom, and why",
     "من يدين لمن، ولماذا",
     None, (1856, 1820)),
    # The cost itself: what it was, who paid, whether it is settled.
    ("entry", (0, 0),
     "What it was, who paid, and if it is settled",
     "ما كانت، ومن دفع، وهل تمت التسوية",
     None, (1874, 1883)),
    # The chapter, first rule open.
    ("chapter", (0, 0),
     "The rules behind the money",
     "القواعد التي تحكم المصاريف",
     None, (1720, 1643)),
    # The list, with the month's total and the entries under it.
    ("records", (0, 0),
     "Every entry, and the month's total",
     "كل قيد، وإجمالي الشهر",
     None, (1893, 1893)),
]

SEARCH = {}
FEATURE = {}
