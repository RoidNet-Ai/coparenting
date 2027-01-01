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
    ("records", (0, 0),
     "Every shared cost in one list",
     "كل مصروف مشترك في قائمة واحدة",
     None, (2360, 2360)),
    ("profile", (0, 0),
     "Your child details on one page",
     "تفاصيل طفلك في صفحة واحدة",
     None, (2360, 2360)),
    ("library", (0, 0),
     "Guides for schedule, money and school",
     "أدلة للجدول والمصاريف والمدرسة",
     None, (2565, 2491)),
    ("chapter_schedule", (0, 0),
     "A clear schedule both parents can follow",
     "جدول واضح يستطيع الوالدان اتباعه",
     None, (2565, 2491)),
    ("chapter_handover", (0, 0),
     "Handovers that stay calm",
     "تسليم هادئ دون توتر",
     None, (2565, 2491)),
    ("settings", (0, 0),
     "Export the record as a file you own",
     "صدر السجل في ملف خاص بك",
     None, (2360, 2360)),
]

PLAY = [
    ("entry", (0, 0),
     "What it was, who paid, and if it is settled",
     "ما كانت، ومن دفع، وهل تمت التسوية",
     None, (1808, 1820)),
    ("chapter", (0, 0),
     "The rules behind the money",
     "القواعد التي تحكم المصاريف",
     None, (1885, 1785)),
    ("records", (0, 0),
     # The caption counts the eleven from the badge and the total from the card,
     # both of which the frame shows.
     "Eleven entries, and the month's total",
     "11 قيدا والمبلغ الكلي للشهر",
     # 1389, capture row 1160: the paper between the totals card and the list.
     # 1615 put the edge at capture row 1470, six rows past the row the app's own
     # list viewport clips at 1464, so the frame ended on a row sliced inside the
     # picture. Ending inside the list card at 1571 kept that sliced row visible
     # with blank paper under it, which reads as a broken screen. This ends above
     # the list, so the last thing in the frame is the totals card closing.
     # The caption still says what the frame shows: the eleven entries are the
     # badge and the month's total is the number on that card.
     None, (1905, 1906)),
    # The calculator page is out of the Play set: its content ends at capture
    # row 1264 (English) and 1185 (Arabic), so a card of it fills about a
    # third of the canvas whatever row the crop ends on - 22.1% dead band in
    # English and 25.7% in Arabic, over the 25% rule in one language, and the
    # rule says the frame drops in both. The thinness is the app's own page,
    # not the frame: see the note on it in the report.
    ("home", (0, 0),
     "The month at a glance, and what it costs",
     "الشهر في لمحة وما يكلفه",
     None, (1720, 1724)),
    ("statement", (0, 0),
     "Who owes whom, and the arithmetic behind it",
     "من يدين لمن، والحساب الذي خلفه",
     None, (1720, 1724)),
    ("profile", (0, 0),
     "Your child details on one page",
     "تفاصيل طفلك في صفحة واحدة",
     None, (1720, 1724)),
    ("library", (0, 0),
     "Guides for schedule, money and school",
     "أدلة للجدول والمصاريف والمدرسة",
     None, (1650, 1844)),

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
    "promise_ar": "الأيام والتسليم والمصاريف المشتركة تسجل وقت حدوثها.",
}
