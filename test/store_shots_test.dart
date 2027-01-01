// Store-art captures, not regression goldens.
//
// These frames feed store/screenshots/tools/render.py. Every frame is the app's
// own widget tree drawn at phone size and written straight to PNG: no painted
// screens, nothing compared by the suite.
//
//   flutter test test/store_shots_test.dart
//
// Records and the profile are seeded through the same prefs keys the app reads,
// so the screens show filled, believable entries in both languages.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coparenting/app.dart';
import 'package:coparenting/core/theme.dart';
import 'package:coparenting/data/store.dart';
import 'package:coparenting/ui/library_page.dart';
import 'package:coparenting/ui/profile_page.dart';
import 'package:coparenting/ui/signature_page.dart';
import 'package:coparenting/ui/record_editor.dart';
import 'package:coparenting/ui/tools_page.dart';
import 'package:coparenting/ui/settings_page.dart';

import 'package:clock/clock.dart';

/// The instant every frame is drawn at: the day the set was shot. These screens
/// print dates and countdowns, so a capture taken on the wall clock asserts that
/// day - a countdown moves a day per day and the frame goes red with no commit
/// to blame. The harness pins the clock here; lib/ reads it through clock.now().
final DateTime kShotAt = DateTime.utc(2026, 12, 21, 9, 30);

/// A capture test with the clock frozen at [kShotAt] for the whole body, so
/// every date on every frame comes from the pin and not from the runner.
void shotTest(String description, Future<void> Function(WidgetTester tester) body,
    {dynamic skip, Timeout? timeout, List<String>? tags}) {
  testWidgets(description,
      (tester) => withClock(Clock.fixed(kShotAt), () => body(tester)),
      skip: skip, timeout: timeout, tags: tags);
}

// A month of a two-home week: shared costs, one handover, a weekend, and the
// notes that hold them together. Amounts are whole dollars, which is what the
// app stores (cost_split multiplies by 100 for cents).
const _recordsEn = [
  {'item': 'School bus, December', 'kind': 'expense', 'parent': 'me', 'amount': 180, 'date': '2026-12-01', 'agreed': true, 'settled': false, 'note': 'Term 2, paid on the 1st.'},
  {'item': 'Dentist filling', 'kind': 'medical', 'parent': 'other', 'amount': 240, 'date': '2026-12-05', 'agreed': true, 'settled': false, 'note': 'Second visit due in January.'},
  {'item': 'Winter coat', 'kind': 'expense', 'parent': 'me', 'amount': 120, 'date': '2026-12-08', 'agreed': true, 'settled': true, 'note': 'Bought a size up, for next year too.'},
  {'item': 'Football club', 'kind': 'expense', 'parent': 'me', 'amount': 95, 'date': '2026-12-03', 'agreed': false, 'settled': false, 'note': 'Waiting on the split.'},
  {'item': 'School photos', 'kind': 'school', 'parent': 'other', 'amount': 25, 'date': '2026-12-06', 'agreed': true, 'settled': true, 'note': ''},
  {'item': 'Inhaler refill', 'kind': 'medical', 'parent': 'me', 'amount': 60, 'date': '2026-12-04', 'agreed': true, 'settled': false, 'note': 'Pharmacy on Mill Street.'},
  {'item': 'School trip', 'kind': 'expense', 'parent': 'shared', 'amount': 45, 'date': '2026-12-10', 'agreed': true, 'settled': false, 'note': 'Both paid half at the office.'},
  {'item': 'Handover, Friday', 'kind': 'exchange', 'parent': 'shared', 'amount': 0, 'date': '2026-12-11', 'agreed': true, 'settled': true, 'note': 'At the school gate, 17:00.'},
  {'item': 'Weekend', 'kind': 'time', 'parent': 'shared', 'amount': 0, 'date': '2026-12-12', 'agreed': true, 'settled': true, 'note': 'Saturday morning to Sunday evening.'},
  {'item': 'Bus pass top-up', 'kind': 'expense', 'parent': 'other', 'amount': 30, 'date': '2026-12-07', 'agreed': true, 'settled': false, 'note': ''},
  {'item': 'Dentist appointment', 'kind': 'note', 'parent': 'other', 'amount': 0, 'date': '2026-12-09', 'agreed': true, 'settled': true, 'note': 'Check-up booked for the 9th.'},
];

const _recordsAr = [
  {'item': 'حافلة المدرسة، ديسمبر', 'kind': 'expense', 'parent': 'me', 'amount': 180, 'date': '2026-12-01', 'agreed': true, 'settled': false, 'note': 'الفصل الثاني، دُفعت في الأول.'},
  {'item': 'حشوة الأسنان', 'kind': 'medical', 'parent': 'other', 'amount': 240, 'date': '2026-12-05', 'agreed': true, 'settled': false, 'note': 'زيارة ثانية في يناير.'},
  {'item': 'معطف الشتاء', 'kind': 'expense', 'parent': 'me', 'amount': 120, 'date': '2026-12-08', 'agreed': true, 'settled': true, 'note': 'مقاس أكبر، للسنة القادمة أيضاً.'},
  {'item': 'نادي كرة القدم', 'kind': 'expense', 'parent': 'me', 'amount': 95, 'date': '2026-12-03', 'agreed': false, 'settled': false, 'note': 'بانتظار التقسيم.'},
  {'item': 'صور المدرسة', 'kind': 'school', 'parent': 'other', 'amount': 25, 'date': '2026-12-06', 'agreed': true, 'settled': true, 'note': ''},
  {'item': 'بخاخ الربو', 'kind': 'medical', 'parent': 'me', 'amount': 60, 'date': '2026-12-04', 'agreed': true, 'settled': false, 'note': 'صيدلية شارع ميل.'},
  {'item': 'رحلة مدرسية', 'kind': 'expense', 'parent': 'shared', 'amount': 45, 'date': '2026-12-10', 'agreed': true, 'settled': false, 'note': 'دفع الطرفان النصف في المكتب.'},
  {'item': 'تسليم الجمعة', 'kind': 'exchange', 'parent': 'shared', 'amount': 0, 'date': '2026-12-11', 'agreed': true, 'settled': true, 'note': 'عند بوابة المدرسة، 17:00.'},
  {'item': 'نهاية الأسبوع', 'kind': 'time', 'parent': 'shared', 'amount': 0, 'date': '2026-12-12', 'agreed': true, 'settled': true, 'note': 'من صباح السبت إلى مساء الأحد.'},
  {'item': 'تعبئة بطاقة الحافلة', 'kind': 'expense', 'parent': 'other', 'amount': 30, 'date': '2026-12-07', 'agreed': true, 'settled': false, 'note': ''},
  {'item': 'موعد الأسنان', 'kind': 'note', 'parent': 'other', 'amount': 0, 'date': '2026-12-09', 'agreed': true, 'settled': true, 'note': 'فحص محجوز في التاسع.'},
];

// The profile, group by group, in the field ids assets/spec.json declares.
const _profileEn = {
  'schoolName': 'Mill Street Primary',
  'schoolYear': 'Year 4, room 6',
  'teacher': 'Ms. Haddad',
  'schoolPhone': '',
  'schoolHours': '08:40 to 15:15',
  'transport': 'Bus 42, school gate',
  'termDates': 'Term ends 18 December',
  'doctor': 'Dr. Osei, Mill Street surgery',
  'doctorPhone': '',
  'dentist': 'Bridge Dental',
  'allergies': 'Penicillin',
  'medication': 'Inhaler, one puff each morning',
  'conditions': 'Mild asthma',
  'bloodType': 'O+',
  'insurance': 'Policy 4471-88',
  'contact1': 'Aunt Rana',
  'contact2': 'Mrs. Cole, next door',
  'otherParent': 'Yusuf',
  'hospital': "St. Anne's, emergency",
  'consent': 'Signed 12 September',
  'bedtime': '20:30 on school nights',
  'food': 'No nuts, no shellfish',
  'comfort': 'The blue blanket and the owl',
  'screens': 'Half an hour after homework',
  'schoolRun': 'Monday and Wednesday, 08:20',
  'birthday': '14 March',
  'renewals': 'Passport March 2027, insurance January',
  'review': 'Every six months, next in May',
};

const _profileAr = {
  'schoolName': 'مدرسة ميل ستريت الابتدائية',
  'schoolYear': 'الصف الرابع، غرفة 6',
  'teacher': 'الأستاذة هدى',
  'schoolPhone': '',
  'schoolHours': '08:40 إلى 15:15',
  'transport': 'الحافلة 42، بوابة المدرسة',
  'termDates': 'ينتهي الفصل في 18 ديسمبر',
  'doctor': 'د. عيسى، عيادة ميل ستريت',
  'doctorPhone': '',
  'dentist': 'عيادة الجسر للأسنان',
  'allergies': 'البنسلين',
  'medication': 'بخاخ، نفخة كل صباح',
  'conditions': 'ربو خفيف',
  'bloodType': 'O+',
  'insurance': 'بوليصة 4471-88',
  'contact1': 'الخالة رنا',
  'contact2': 'الجارة أم سامي',
  'otherParent': 'يوسف',
  'hospital': 'مستشفى سانت آن، الطوارئ',
  'consent': 'موقّع في 12 سبتمبر',
  'bedtime': '20:30 في ليالي المدرسة',
  'food': 'لا مكسرات ولا محار',
  'comfort': 'البطانية الزرقاء والبومة',
  'screens': 'نصف ساعة بعد الواجب',
  'schoolRun': 'الاثنين والأربعاء، 08:20',
  'birthday': '14 مارس',
  'renewals': 'الجواز مارس 2027، التأمين يناير',
  'review': 'كل ستة أشهر، الموعد القادم في مايو',
};

// The money chapter, worked through: the first task of every rule done.
const _tasks = <String, bool>{
  'c1t1': true, 'c1t2': true,
  'c2t1': true,
  'c3t1': true,
  'c4t1': true,
  'c5t1': true,
  'a1t1': true, 'a1t2': true, 'a2t1': true,
  'b1t1': true,
};

/// Where the frames go, found from wherever the test runner starts: the first
/// ancestor that holds a store/ directory. Keeps the captures out of test/.
String captureDir() {
  var d = Directory.current;
  for (var i = 0; i < 4; i++) {
    if (Directory('${d.path}/store').existsSync()) return '${d.path}/store/captures';
    d = d.parent;
  }
  return 'store/captures';
}

Future<ByteData> _fontBytes(String path) async {
  final bytes = await File('store/screenshots/tools/fonts/$path').readAsBytes();
  return ByteData.view(Uint8List.fromList(bytes).buffer);
}

Future<void> _loadFonts() async {
  final en = FontLoader('Noto Sans')
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/noto/NotoSans-Bold.ttf'));
  await en.load();
  final ar = FontLoader('Almarai')
    ..addFont(_fontBytes('almarai/Almarai-Regular.ttf'))
    ..addFont(_fontBytes('almarai/Almarai-Bold.ttf'))
    ..addFont(_fontBytes('almarai/Almarai-ExtraBold.ttf'));
  await ar.load();
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<AppController> _boot({required bool arabic}) async {
  // Every capture is its own pump, and the app is booted again for each
  // language. Without the reset the second boot hangs on a getInstance() whose
  // completer the previous boot already completed.
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'records': jsonEncode(arabic ? _recordsAr : _recordsEn),
    'tasks': jsonEncode(_tasks),
    'profile': jsonEncode(arabic ? _profileAr : _profileEn),
    'example_seeded': true,
    'example_active': false,
    'intro_seen': true,
    'language': arabic ? 'ar' : 'en',
    'currency': 'USD',
  });
  return AppController.load();
}

/// Where the current pass writes. Apple captures go to store/captures, Play
/// captures to store/captures_play: same screens, same seeds, two sizes.
String _shootDir = '';

Future<void> _shoot(WidgetTester tester, GlobalKey key, String name) async {
  final dir = _shootDir.isEmpty ? captureDir() : _shootDir;
  final path = '$dir/$name.png';
  // Always write: a helper that returns early when the PNG exists makes a
  // capture run a no-op, and a no-op is indistinguishable from success in the
  // log. The set cannot go stale if it cannot be refreshed.
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
    image.dispose();
  });
  // The evidence beside the picture. A guard downstream cannot tell a real
  // screen from a blank one by pixels alone, and the store-capture lane refuses
  // a frame with no evidence: a widget lane writes the tree it shot, at the
  // moment of the shot, named for the frame. The dump names the frame and the
  // screen, so a dump copied beside thirty frames proves nothing and is refused.
  final tree = StringBuffer();
  tree.writeln('frame: $name.png');
  tree.writeln('screen: $name');
  final seenTexts = <String>{};
  String? appRoot;
  var errorWidget = false;
  void walk(Element e, int depth) {
    if (depth > 240) return;
    final w = e.widget;
    final type = w.runtimeType.toString();
    if (type == 'ErrorWidget') errorWidget = true;
    if (appRoot == null && (type == 'RoidApp' || type == 'AppScope')) {
      appRoot = type;
    }
    if (type.startsWith('_') ||
        type.contains('Inherited') ||
        type.contains('Builder')) {
      e.visitChildren((c) => walk(c, depth));
      return;
    }
    final label = w is Text ? (w.data ?? w.textSpan?.toPlainText() ?? '') : '';
    if (label.isNotEmpty) seenTexts.add(label);
    tree.writeln('${'  ' * depth}$type${label.isEmpty ? '' : ' "$label"'}');
    // The box, in logical pixels of the capture: a crop that has to land in a
    // gap needs to know where the boxes are, and a contrast threshold cannot
    // tell a filled field from the page - it offered a cut through the middle
    // of the notes box on google-play/01. A RenderBox knows its own rect, so
    // the dump carries it and no threshold decides what is content.
    final ro = e.renderObject;
    if (ro is RenderBox && ro.hasSize && ro.attached) {
      final o = ro.localToGlobal(Offset.zero);
      final full = o.dx <= 0.5 && o.dy <= 0.5 &&
          ro.size.width >= 359.5 && ro.size.height >= 639.5;
      // Full-screen wrappers are not boxes the eye sees; writing them would put
      // a rect over every row of the frame and there would be no gap anywhere.
      if (!full) {
        tree.writeln('box: $type ${o.dx.toStringAsFixed(1)},${o.dy.toStringAsFixed(1)},'
            '${ro.size.width.toStringAsFixed(1)},${ro.size.height.toStringAsFixed(1)}');
      }
    }
    e.visitChildren((c) => walk(c, depth + 1));
  }

  final root = tester.binding.rootElement;
  if (root != null) walk(root, 0);
  for (final text in tester.widgetList<Text>(find.byType(Text))) {
    final label = text.data ?? text.textSpan?.toPlainText() ?? '';
    if (label.isNotEmpty) seenTexts.add(label);
  }
  // The guard reads these by name: frame, root, error-widget, then one text
  // line per visible string. Any other spelling is a field it does not see.
  tree.writeln('root: ${appRoot ?? ""}');
  tree.writeln('route: ${appRoot == null ? "" : "/"}');
  tree.writeln('error-widget: ${errorWidget ? "present" : "absent"}');
  for (final label in seenTexts) {
    tree.writeln('text: $label');
  }
  File('$dir/tree-$name.txt').writeAsStringSync(tree.toString());
}

/// The app's own theme and scope around one page, so a capture does not depend
/// on tapping through an animated shell.
Future<void> _pumpPage(
  WidgetTester tester,
  AppController controller,
  GlobalKey key,
  Widget page,
) async {
  await tester.pumpWidget(
    RepaintBoundary(
      key: key,
      child: AppScope(
        controller: controller,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(controller.spec, Brightness.light,
              arabic: controller.arabic),
          locale: controller.arabic ? const Locale('ar') : const Locale('en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: page,
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  // The test renderer draws shadows as solid shapes by default, which turns a
  // soft card shadow into a black ring. Draw the real shadow.
  debugDisableShadows = false;

  setUpAll(() async {
    Directory(captureDir()).createSync(recursive: true);
    await _loadFonts();
  });

  // One test, two boots: a second test in the same file hangs on the prefs
  // instance the first one completed. Verified on the app this harness is
  // copied from; the rule travels with the harness.
  shotTest('capture en and ar frames', (tester) async {
    debugDisableShadows = false;
    addTearDown(() => debugDisableShadows = true);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Apple 6.7in at 1170x2900, then Play's 9:16 at 1080x1920 (360x640 logical,
    // a real Play phone). Same pages, same seeds, measured separately: the Play
    // card is a different height, so its bands are not the Apple ones.
    for (final pass in const [
      (size: Size(1170, 2900), dir: ''),
      (size: Size(1080, 1920), dir: '_play'),
      // The tablet pass: the canvas is the capture, so the card is the whole
      // screen and the set needs no crop of its own.
      (size: Size(2064, 2752), dir: '_ipad'),
    ]) {
      tester.view.physicalSize = pass.size;
      tester.view.devicePixelRatio = 3.0;
      _shootDir = captureDir() + pass.dir;
      Directory(_shootDir).createSync(recursive: true);

      for (final arabic in [false, true]) {
        final suffix = arabic ? '_ar' : '';
        final controller = await _boot(arabic: arabic);
        final key = GlobalKey();
        await tester.pumpWidget(
          RepaintBoundary(key: key, child: RoidApp(controller: controller)),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));

        // The month: the statement, who owes what, and the week's entries.
        await _shoot(tester, key, 'home$suffix');

        // Every entry, with the filters and the totals.
        await tester.tap(find.byType(NavigationDestination).at(1));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 600));
        await _shoot(tester, key, 'records$suffix');

        // The tools list is a menu of three rows and a blank page under it, so
        // the frame is a calculator actually run instead: three receipts added
        // up to the month's total.
        final toolKey = GlobalKey();
        final tool = controller.spec.tools.firstWhere(
          (t) => t.id == 'monthly',
          orElse: () => controller.spec.tools.first,
        );
        await _pumpPage(tester, controller, toolKey, ToolPage(tool: tool));
        final inputs = find.byType(TextField);
        if (inputs.evaluate().length >= 3) {
          await tester.enterText(inputs.at(0), '180');
          await tester.enterText(inputs.at(1), '240');
          await tester.enterText(inputs.at(2), '120');
          // Drop the caret and the focus ring before the shot: a field still
          // focused is a screenshot of someone typing, not of a result.
          FocusManager.instance.primaryFocus?.unfocus();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 400));
        }
        await _shoot(tester, toolKey, 'total$suffix');

        // The child's details: school, health, who to call, the ordinary day.
        final profileKey = GlobalKey();
        await _pumpPage(tester, controller, profileKey, const ProfilePage());
        await _shoot(tester, profileKey, 'profile$suffix');

        // One shared cost, open: the dentist's filling, paid by the other
        // parent, agreed and not yet settled.
        final entryKey = GlobalKey();
        await _pumpPage(
          tester,
          controller,
          entryKey,
          RecordEditorPage(
            record: Map<String, dynamic>.from(
              (arabic ? _recordsAr : _recordsEn)[1],
            ),
          ),
        );
        await _shoot(tester, entryKey, 'entry$suffix');

        // The money chapter, with its first rule open so the frame shows the
        // steps and not only the headings.
        final chapterKey = GlobalKey();
        final chapter = controller.content.chapters.firstWhere(
          (c) => c.id == 'money',
          orElse: () => controller.content.chapters.first,
        );
        await _pumpPage(
          tester,
          controller,
          chapterKey,
          ChapterPage(chapter: chapter),
        );
        final tile = find.byType(ExpansionTile).first;
        if (tile.evaluate().isNotEmpty) {
          await tester.tap(tile);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _shoot(tester, chapterKey, 'chapter$suffix');

        // The statement: who owes whom and the arithmetic behind it, on the
        // page the money card opens. The home screen now puts the calendar
        // first, which pushes the card itself below the fold.
        final stmtKey = GlobalKey();
        await _pumpPage(tester, controller, stmtKey, const StatementPage());
        await _shoot(tester, stmtKey, 'statement$suffix');


        final libraryKey = GlobalKey();
        await _pumpPage(tester, controller, libraryKey, const LibraryPage());
        await _shoot(tester, libraryKey, 'library$suffix');

        final settingsKey = GlobalKey();
        await _pumpPage(tester, controller, settingsKey, const SettingsPage());
        await _shoot(tester, settingsKey, 'settings$suffix');

        final scheduleKey = GlobalKey();
        await _pumpPage(
          tester,
          controller,
          scheduleKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'schedule'),
          ),
        );
        final scheduleTile = find.byType(ExpansionTile).first;
        if (scheduleTile.evaluate().isNotEmpty) {
          await tester.tap(scheduleTile);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _shoot(tester, scheduleKey, 'chapter_schedule$suffix');

        final handoverKey = GlobalKey();
        await _pumpPage(
          tester,
          controller,
          handoverKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'handover'),
          ),
        );
        final handoverTile = find.byType(ExpansionTile).first;
        if (handoverTile.evaluate().isNotEmpty) {
          await tester.tap(handoverTile);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _shoot(tester, handoverKey, 'chapter_handover$suffix');

        final schoolKey = GlobalKey();
        await _pumpPage(
          tester,
          controller,
          schoolKey,
          ChapterPage(
            chapter: controller.content.chapters.firstWhere((c) => c.id == 'school'),
          ),
        );
        final schoolTile = find.byType(ExpansionTile).first;
        if (schoolTile.evaluate().isNotEmpty) {
          await tester.tap(schoolTile);
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 500));
        }
        await _shoot(tester, schoolKey, 'chapter_school$suffix');

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      }
    }
  }, timeout: const Timeout(Duration(seconds: 240)));
}
