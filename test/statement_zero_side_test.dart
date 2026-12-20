import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coparenting/app.dart';
import 'package:coparenting/data/store.dart';
import 'package:coparenting/ui/signature_page.dart';

/// A month where only one parent paid used to explain the other parent's share
/// as "of the $0 the other parent paid, $0 is still open and half of it is $0".
/// The page now prints the clause that has something to say.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a month where one parent paid nothing prints no zero clause',
      (tester) async {
    final month =
        '${DateTime.now().year}-${DateTime.now().month.toString().padLeft(2, '0')}-12';
    final records = [
      {'id': 'a', 'item': 'School bus, December', 'kind': 'expense', 'parent': 'me', 'amount': 1800, 'settled': false, 'date': month, 'agreed': true, 'note': ''},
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
    final total = 'You paid ${money(1800)}: ${money(1800)} of shared costs.';
    final balance = 'Of the ${money(1800)} you paid, all of it is still open '
        'and half of it is ${money(900)}. The other parent paid nothing this '
        'month. The difference between those two halves is the balance: '
        '${money(900)}.';
    expect(find.text(total), findsOneWidget,
        reason: 'the total sentence is not "$total"');
    expect(find.text(balance), findsOneWidget,
        reason: 'the balance sentence is not "$balance"');
    expect(find.textContaining('paid ${money(0)}:'), findsNothing,
        reason: 'the total sentence still names a parent who paid nothing');
    expect(find.textContaining('is still open and half of it is ${money(0)}'),
        findsNothing,
        reason: 'the zero clause is still on the page');
  });
}
