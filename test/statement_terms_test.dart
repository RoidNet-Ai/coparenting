import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coparenting/app.dart';
import 'package:coparenting/data/store.dart';
import 'package:coparenting/ui/signature_page.dart';

/// The statement's opening sentence totalled three quantities - what each parent
/// paid and what went into the shared pot - and named two of them, so the terms
/// did not add to the total it printed. Every number was right; only the
/// sentence was wrong. This holds the sentence to naming every term.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the statement names every term it totals', (tester) async {
    final month = '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-12';
    final records = [
      {'id': 'a', 'kind': 'expense', 'parent': 'me', 'amount': 100, 'settled': false, 'date': month, 'title': 'School trip'},
      {'id': 'b', 'kind': 'expense', 'parent': 'other', 'amount': 30, 'settled': false, 'date': month, 'title': 'Boots'},
      {'id': 'c', 'kind': 'expense', 'parent': 'joint', 'amount': 45, 'settled': false, 'date': month, 'title': 'Shared pot'},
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
    final mine = money(100), theirs = money(30), pot = money(45), total = money(175);
    final sentence = c.strings.t('statementReconcile', {
      'mine': mine,
      'theirs': theirs,
      'pot': pot,
      'total': total,
    });
    expect(find.text(sentence), findsOneWidget,
        reason: 'the statement sentence is not "$sentence"');
    for (final term in [mine, theirs, pot, total]) {
      expect(sentence.contains(term), isTrue,
          reason: 'the sentence does not name $term, so its terms cannot add up');
    }
  });
}
