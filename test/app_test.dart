import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coparenting/app.dart';
import 'package:coparenting/core/l10n.dart';
import 'package:coparenting/data/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every English key has an Arabic line', () {
    final en = baseStrings['en']!;
    final ar = baseStrings['ar']!;
    for (final key in en.keys) {
      expect(ar.containsKey(key), isTrue, reason: 'missing Arabic for $key');
      expect(ar[key]!.trim().isEmpty, isFalse, reason: 'empty Arabic for $key');
    }
  });

  test('arabic-indic digits are rewritten', () {
    expect(latinDigits('\u0661\u0662\u0663'), '123');
  });

  test('strings interpolate arguments, and counts take the right form', () {
    final en = L('en', baseStrings['en']!);
    final ar = L('ar', baseStrings['ar']!);
    expect(en.t('recordsCount.many', {'n': '7'}), contains('7'));
    expect(en.tn('recordsCount', 7), contains('7'));
    expect(ar.tn('itemsCount', 1), 'عنصر واحد');
    expect(ar.tn('itemsCount', 2), 'عنصران');
    // A number run carries bidi isolates now, so the comparison strips the
    // marks the way statement_balance_sentence_test does: the digits and the
    // words are what this test is about, not the invisible marks around them.
    String plain(String v) => v.replaceAll(RegExp('[\u200e\u200f\u202a-\u202e\u2066-\u2069]'), '');
    expect(plain(ar.tn('itemsCount', 5)), '5 عناصر');
    expect(plain(ar.tn('itemsCount', 46)), '46 عنصراً');
    expect(plain(ar.tn('recordsCount', 4)), '4 سجلات');
    expect(plain(ar.tn('recordsCount', 12)), '12 سجلاً');
  });

  testWidgets('the app opens with its own spec and content', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final controller = await AppController.load();
    expect(controller.spec.id.isNotEmpty, isTrue);
    expect(controller.spec.fields.isNotEmpty, isTrue);
    expect(controller.content.chapters.isNotEmpty, isTrue);
    expect(controller.content.taskCount > 0, isTrue);
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(Scaffold), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
