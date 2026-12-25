# -*- coding: utf-8 -*-
"""The Co-Parent store set, frame by frame.

Every frame is a real capture from store/captures (Apple) or
store/captures_play (Play), written by the app's own widget test
(test/store_shots_test.dart). Nothing here draws an app screen.

Re-measured at f6d64a4. Three statement copy fixes landed since the last set
(cb4c480, 8f60a1a, f6d64a4): the sentence now names the shared pot it totals, a
month with no pot names two terms, and a side that paid nothing is not a term.
The statement frame that was held out of the set is back in, because the
sentence it was held for is now true.

The two stores carry different screens. Play's 9:16 window reaches no gap on the
home screen (the grid card runs to the bottom edge), so Play opens on the entry
and carries the records and tools screens, which Apple cannot show without a
card a third of the canvas tall. Rows are in MEASUREMENTS.md.
"""

APP = {
    "name_en": "Co-Parent Calendar & Costs",
    "name_ar": "تقويم الحضانة والمصاريف",
    "palette": dict(primary="#4A5D7E", paper="#F6F3F0", accent="#B4703F", ink="#1A1817"),
    "motif": "calendar",
    "captures_dir": "store/captures",
    "captures_dir_play": "store/captures_play",
    "captures_commit": "5e267f8",
    "phone_bottom": True,
}

# capture, offset (en, ar), caption en, caption ar, height, bottom (en, ar)
# No search frame: the stores search this app by name, and a frame of a
# search result is a picture of the store, not of the app.
SEARCH = {}

APPLE = [
    ("home", (0, 0),
     "The month at a glance, and what it costs",
     "الشهر في لمحة،\nوما يكلفه",
     None, (2360, 2360)),
    ("statement", (0, 0),
     "Who owes whom, and the arithmetic behind it",
     "من يدين لمن، والحساب الذي خلفه",
     None, (2648, 2589)),
    ("entry", (0, 0),
     "What it was, who paid, and if it is settled",
     "ما كانت، ومن دفع، وهل تمت التسوية",
     None, (2316, 2312)),
    ("chapter", (0, 0),
     "The rules behind the money",
     "القواعد التي تحكم المصاريف",
     None, (2565, 2491)),
]

PLAY = [
    ("entry", (0, 0),
     "What it was, who paid, and if it is settled",
     "ما كانت، ومن دفع، وهل تمت التسوية",
     None, (1720, 1724)),
    ("chapter", (0, 0),
     "The rules behind the money",
     "القواعد التي تحكم المصاريف",
     None, (1650, 1844)),
    ("records", (0, 0),
     # The caption counts the eleven from the badge and the total from the card,
     # both of which the frame shows.
     "Eleven entries, and the month's total",
     "أحد عشر قيداً، وإجمالي الشهر",
     # 1571, capture row 1410, the paper between the first entry row and the one
     # under it. 1615 put the frame's edge at capture row 1470, six rows past the
     # row the app's own list viewport clips at 1464: the clipped row's glyphs
     # were already cut in the capture, so no bottom below 1464 ends on a whole
     # row. 1431 ended on the next row's icon instead - a pale grey fill the ink
     # rule does not count - leaving five rows of it along the edge. At 1410 the
     # last row is whole and the list card runs to the edge.
     None, (1571, 1571)),
    ("total", (0, 0),
     # The sum sits below this window, so the caption does not promise it.
     "Three costs, typed in and ready to add",
     "ثلاث تكاليف مدخلة، جاهزة للجمع",
     None, (1495, 1427)),
]

FEATURE = {
    # The home capture: the month card is the screen the promise is about.
    "capture": "home",
    # The app's own sentence, trimmed to what one graphic can carry: the intro
    # says "Days, handovers, swaps and shared costs, recorded as they happen
    # rather than argued about later." The frame's headline says "The month at a
    # glance, and what it costs", so the graphic names the same three things and
    # adds only the reason the app exists.
    "promise_en": "Days, handovers and shared costs, recorded as they happen.",
    "promise_ar": "الأيام وعمليات التسليم والتكاليف المشتركة، تُسجل حين تحدث.",
}
