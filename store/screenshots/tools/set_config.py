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
    # No captures_commit literal. The stamp is read from the capture run's own
    # record (captures_stamp below), because a hand-written sha is a claim about
    # a run nobody can check: 5e267f8 sat here through three app commits.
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
     # 2220 both languages: the old 2360 put the edge through a record row's date
    # line in both languages, with the row's own text running past it. The gap
    # above that row is logical 729.7-752.0; the cut sits at 740, so the last
    # complete row ends with 10 px of paper under it and the sliced row is out of
    # the frame rather than cut by it.
    None, (2220, 2220)),
    ("profile", (0, 0),
     "Your child details on one page",
     "تفاصيل طفلك في صفحة واحدة",
     # 2360 both languages: the last line of the details card ends at logical
    # 780.3 and the next divider is at 797.3, so 2360 leaves 6.4 px of paper
    # under the line and 10.6 px above the divider. 2400 was tried first and put
    # the frame on that divider, which reads as a rule at the card's edge.
    None, (2360, 2360)),
    ("library", (0, 0),
     "Guides for schedule, money and school",
     "أدلة للجدول والمصاريف والمدرسة",
     # 2346 en / 2274 ar: 2565 and 2491 landed inside the third guide's body text
    # in both languages. English's gap is 776.7-788.7 and the cut sits at 782.
    # Arabic's first attempt at 2325 (logical 775) still ended 10 px below the
    # third tile's top border at 764.3, so the tile showed as a hairline at the
    # edge; 2274 sits in the gap between the second tile closing at 751.7 and
    # that border, so the second guide is the last thing in the frame.
    None, (2346, 2274)),
    ("chapter_schedule", (0, 0),
     "A clear schedule both parents can follow",
     "جدول واضح يستطيع الوالدان اتباعه",
     # 2615 en / 2394 ar: the Arabic edge at 2491 cut the top pixels of the next
    # tile's first line, and 2451 still ended below that tile's top border at
    # 808. 2394 sits in the 19 px gap above it. English at 2565 ended 20 px
    # short of the visible tile's own bottom border at 2585, which left the tile
    # open at the card's edge; 2615 sits 27 px under that border and 32 px above
    # the next tile's top border at 2647, the same split the Arabic frame has.
    None, (2615, 2394)),
    ("chapter_handover", (0, 0),
     "Handovers that stay calm",
     "تسليم هادئ دون توتر",
     # 2412 en / 2319 ar: 2565 and 2491 cut the Mark all done button through its
    # text in both languages - a control sliced by the edge, which is the thing
    # she flagged on Play 03. 2475 and 2385 still ended below the button's top
    # border (814 en, 783.3 ar), which showed as a hairline at the edge. These
    # cuts sit in the gaps above those borders, so the last tile closes whole and
    # the button is out of the frame.
    None, (2412, 2319)),
    ("settings", (0, 0),
     "Export the record as a file you own",
     "صدر السجل في ملف خاص بك",
     None, (2360, 2360)),
]

PLAY = [
    ("entry", (0, 0),
     "What it was, who paid, and if it is settled",
     "ما كانت، ومن دفع، وهل تمت التسوية",
     # 1758 both languages: the notes field starts at logical 563 and runs past
    # the screen, so no crop shows it whole. The cut goes in the 14 px spacer
    # above it (logical 549-563), leaving the switch row whole with paper under
    # it - the field is then out of the frame rather than sliced by it.
    None, (1758, 1758)),
    ("chapter", (0, 0),
     "The rules behind the money",
     "القواعد التي تحكم المصاريف",
     # 1791 en / 1879 ar: the chapter's last open tile crosses the viewport at
    # logical 576 (en) and 617 (ar); the cut sits above it in each language's
    # own gap, so the tile is out of the frame instead of cut by it.
    None, (1791, 1879)),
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
     # 1813 both languages: the card ends in the gap under the list (capture rows
    # 1696-1744), above the add button and the nav bar. The old 1905/1906 put the
    # edge on the bar's first inked row - the bar came out sliced in both
    # languages, with "تسليم الجمعة" sitting on the card's edge. Ending at 1813
    # leaves 49 capture rows (36 px) of paper under the last row, so the card
    # closes above the button rather than through it.
    None, (1813, 1813)),
    # The calculator page is out of the Play set: its content ends at capture
    # row 1264 (English) and 1185 (Arabic), so a card of it fills about a
    # third of the canvas whatever row the crop ends on - 22.1% dead band in
    # English and 25.7% in Arabic, over the 25% rule in one language, and the
    # rule says the frame drops in both. The thinness is the app's own page,
    # not the frame: see the note on it in the report.
    ("home", (0, 0),
     "The month at a glance, and what it costs",
     "الشهر في لمحة وما يكلفه",
     # 1791 both languages: the add button sits at logical 504-560 and the old
    # 1720/1724 cut through it (538-540 logical). The cut is below the button,
    # which is then whole, and the list card continues past the edge - the
    # legitimate continuing end of rule 15.
    None, (1791, 1791)),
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
    # The eighth frame, and not the calculator. The calculator page's content
    # ends at capture row 1328 (en) and 1253 (ar), so no crop of it is under the
    # 25% rule in both languages - measured again on this run's captures, 30.8%
    # and 34.7% of the canvas empty. The school chapter is a real screen the
    # Play set does not otherwise show, and it fills: 1898 en / 1871 ar, cut at
    # the first blank row of the gap under its last section (1857 en, 1820 ar).
    ("chapter_school", (0, 0),
     "School contacts, health notes, the year's reports",
     "جهات المدرسة وملاحظات الصحة وتقارير السنة",
     None, (1917, 1917)),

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


PROVENANCE = "store/captures/PROVENANCE.json"


def captures_stamp(root=None):
    """The capture run's own record: head, run id, engine revision.

    Written by the capture workflow beside the captures it shot, from the run's
    own environment - never typed here. Returns None when the record is absent,
    which is UNVERIFIED, not a pass: a missing record that reads as verified is
    the defect this exists to prevent.
    """
    import json, os
    base = root or os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
    path = os.path.join(base, PROVENANCE)
    if not os.path.exists(path):
        return None
    try:
        with open(path, encoding="utf-8") as f:
            d = json.load(f)
    except Exception:
        return None
    if not d.get("head"):
        return None
    return d


# The tablet set: the same seven screens, shot at 2064x2752, which is the canvas
# too. The card is the whole capture at that profile (2080 px of card), so no
# offset and no bottom are solved for here - the rows the frame shows are the
# rows the app drew. Captions are the Apple ones where the screen is the same.
IPAD = [
    ("home", (0, 0),
     "The month at a glance, and what it costs",
     "الشهر في لمحة،\nوما يكلفه", 2080, None),
    ("statement", (0, 0),
     "Who owes whom, and the arithmetic behind it",
     "من يدين لمن، والحساب الذي خلفه", 2080, None),
    ("entry", (0, 0),
     "What it was, who paid, and if it is settled",
     "ما كانت، ومن دفع، وهل تمت التسوية", 2080, None),
    ("chapter", (0, 0),
     "The rules behind the money",
     "القواعد التي تحكم المصاريف", 2080, None),
    ("records", (0, 0),
     "Every shared cost in one list",
     "كل مصروف مشترك في قائمة واحدة", 2080, None),
    ("profile", (0, 0),
     "Your child details on one page",
     "تفاصيل طفلك في صفحة واحدة", 2080, None),
    ("library", (0, 0),
     "Guides for schedule, money and school",
     "أدلة للجدول والمصاريف والمدرسة", 2080, None),
]
