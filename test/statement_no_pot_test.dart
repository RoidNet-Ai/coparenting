import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coparenting/app.dart';
import 'package:coparenting/data/store.dart';
import 'package:coparenting/ui/signature_page.dart';

/// A month with no shared pot has two terms, not three. The statement named the
/// pot anyway and printed "$0 went into the shared pot": a term with no value
/// in it, in the one sentence whose job is to add up. This holds a no-pot month
/// to the two-term sentence, and holds that sentence to the total it names.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a month with no pot names two terms, not a zero one',
      (tester) async {
    final month =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-12';
    final records = [
      {'id': 'a', 'kind': 'expense', 'parent': 'me', 'amount': 100, 'settled': false, 'date': month, 'title': 'School trip'},
      {'id': 'b', 'kind': 'expense', 'parent': 'other', 'amount': 30, 'settled': false, 'date': month, 'title': 'Boots'},
    ];
    SharedPreferences.setMockInitialValues({
      'language': 'en',
      'records': jsonEncode(records),
      'examples_seeded': true,
    });
    final c = await AppController.load();
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(RoidApp(controller: c, showIntro: false));
    await tester.pump(const Duration(milliseconds: 300));

    tester.state<NavigatorState>(find.byType(Navigator)).push(
          MaterialPageRoute<void>(builder: (_) => const StatementPage()),
        );
    await tester.pumpAndSettle();

    String money(num v) => formatAmount(v, c.currency, arabic: c.arabic);
    final sentence = c.strings.t('statementReconcileNoPot', {
      'mine': money(100),
      'theirs': money(30),
      'total': money(130),
    });
    expect(find.text(sentence), findsOneWidget,
        reason: 'the statement is not "$sentence"');
    expect(sentence.contains(money(0)), isFalse,
        reason: 'the sentence names a term with no value: $sentence');
    for (final term in [money(100), money(30), money(130)]) {
      expect(sentence.contains(term), isTrue,
          reason: 'the sentence does not name $term, so its terms cannot add up');
    }
  });
}
