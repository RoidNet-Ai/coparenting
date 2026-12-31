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
    "captures_dir_ipad": "store/captures_ipad",
    "captures_commit": "990474a1",  # run 53015690705, green 18:18:38Z: the head the
    # 54 captures were taken at. Not the head the frames were later built on:
    # six commits after it changed the art, and a pointer naming one of those
    # would name a commit that produced no capture at all.
    "phone_bottom": True,
}

# capture, offset (en, ar), caption en, caption ar, height, bottom (en, ar)
# No search frame: the stores search this app by name, and a frame of a
# search result is a picture of the store, not of the app.
SEARCH = {}

# The tablet set. A tablet capture is 2064x2752 and the frame's card holds 2079
# canvas px of it at the profile's width, so the whole screen fits and no frame
# needs a crop: the card is the screen, ending on the app's own bottom edge. The
# phone width is passed for every entry to say exactly that - it is the flag that
# makes the card the capture's own height instead of the profile's bottom line.
IPAD = [
    # No narrowing, and no crop: a tablet capture is 2064x2752, the canvas is the
    # same shape, and at the profile's 1560 px the whole screen is 2080 px tall
    # against 2120 available under the caption. The card is the device.
    ("home", (0, 0), "The month at a glance, and what it costs", "الشهر في لمحة،\nوما يكلفه", None, (None, None), (396, 396)),
    ("statement", (0, 0), "Who owes whom, and the arithmetic behind it", "من يدين لمن، والحساب الذي خلفه", None, (None, None), (396, 396)),
    ("entry", (0, 0), "What it was, who paid, and if it is settled", "ما كانت، ومن دفع، وهل تمت التسوية", None, (None, None), (396, 396)),
    ("chapter", (0, 0), "The rules behind the money", "القواعد التي تحكم المصاريف", None, (None, None), (396, 396)),
    ("records", (0, 0), "Every entry, and what the month totals", "كل قيد، وإجمالي الشهر", None, (None, None), (396, 396)),
    ("profile", (0, 0), "School, health, and the ordinary day", "المدرسة والصحة واليوم العادي", None, (None, None), (396, 396)),
    ("library", (0, 0), "Every chapter, and how far you are", "كل فصل، وكم أنجزت منه", None, (None, None), (396, 396)),
]
# The tablet list is measured but not built yet. At the profile's width a tablet
# card needs 3867 px of canvas against the 2240 the frame has under its caption,
# so every tablet frame has to narrow first - about 903 canvas px, which the
# renderer names in its own refusal. Writing the list before that number is
# solved would leave seven entries that cannot render.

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
    # Narrowed phones: 275 CSS px against the profile's 396. At 396 the card can
    # hold 2015 of the capture's 2900 rows, and this page has content on every
    # one of them, so any cut slices a row. At 275 the whole screen fits inside
    # the frame's card and the frame ends on the app's own bottom edge.
    ("records", (0, 0),
     "Every entry, and what the month totals",
     "كل قيد، وإجمالي الشهر",
     None, (None, None), (275, 275)),
    ("profile", (0, 0),
     "School, health, and the ordinary day",
     "المدرسة والصحة واليوم العادي",
     None, (None, None), (275, 275)),
    ("library", (0, 0),
     "Every chapter, and how far you are",
     "كل فصل، وكم أنجزت منه",
     # Per language: the Arabic chapter titles wrap a line the English ones do
     # not, so the blank row under the third card is at capture row 1856 in
     # English and 2049 in Arabic. A shared number slices a title in one of them.
     # Bands 10.7% and 3.9%.
     None, (2497, 2688)),
]

# Two screens were measured for this set and are not in it, each for a reason
# that is a property of the screen, not of the crop:
#
#   total     the calculator page ends at capture row 1328 of 2900, so a card
#             that reaches the frame's bottom line carries a dead third under the
#             total. This is the frame the earlier set shipped as Play 04 and
#             that was already read out of the set in both languages.
#   overview  the app's first tab is the signature page, so this is the same
#             screen as "home" and not a second frame at all.

PLAY = [
    ("entry", (0, 0),
     "What it was, who paid, and if it is settled",
     "ما كانت، ومن دفع، وهل تمت التسوية",
     None, (1720, 1724)),
    ("chapter", (0, 0),
     "The rules behind the money",
     "القواعد التي تحكم المصاريف",
     # Arabic's page runs past the set's bottom line and its last visible line
     # of text was sliced there. 1740 puts the card's bottom in the capture's
     # paper band at rows 1629 to 1640, measured on the capture rather than
     # guessed: the card loses 84 px and nothing else about the frame changes.
     None, (1650, 1740)),
    ("records", (0, 0),
     # The caption counts the eleven from the badge and the total from the card,
     # both of which the frame shows.
     "Eleven entries, and the month's total",
     "أحد عشر قيداً، وإجمالي الشهر",
     # Narrowed, like the Apple frame. The list runs to the capture's own bottom
     # edge, and the old 1389 cut ended above it at 27.7% in English and 26.2% in
     # Arabic - the two worst bands this set carried. At 350 the whole screen
     # fits the card, the frame ends on the app's own edge with the tab bar in it,
     # and nothing is cut.
     None, (None, None), (350, 350)),
    ("home", (0, 0),
     "The month at a glance, and what it costs",
     "الشهر في لمحة،\nوما يكلفه",
     None, (1760, 1760)),
    ("statement", (0, 0),
     "Who owes whom, and the arithmetic behind it",
     "من يدين لمن، والحساب الذي خلفه",
     None, (1760, 1760)),
    ("library", (0, 0),
     "Every chapter, and how far you are",
     "كل فصل، وكم أنجزت منه",
     None, (1760, 1760)),
    ("profile", (0, 0),
     "School, health, and the ordinary day",
     "المدرسة والصحة واليوم العادي",
     None, (1760, 1760)),
]

# "total" is out of both stores: the calculator page ends at capture row 1328 of
# 2900, so a card that reaches the frame's bottom line carries a dead third under
# the total. The earlier set shipped it as Play 04 and it was read out in both
# languages for exactly that.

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
