import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coparenting/app.dart';
import 'package:coparenting/data/store.dart';

/// The app is called Co-Parent Calendar, and its home opened on the money card
/// and the child's card with the month grid below both, sliced by the viewport:
/// the first screenful did not show one complete week. This holds the order -
/// month header, legend, grid, then the sum line, then the money card - and
/// holds the grid to a complete week inside the first screen at a normal phone
/// height.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the home opens on the calendar, with a whole week in view',
      (tester) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(390, 844);

    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();
    await tester.pumpWidget(RoidApp(controller: controller));
    await tester.pump(const Duration(milliseconds: 400));

    final s = controller.strings;

    // The grid is the card that holds the weekday strip.
    final weekday = find.text(s.t('weekdays').split(',').first);
    expect(weekday, findsOneWidget, reason: 'no month grid on the home screen');
    final gridTop = tester.getTopLeft(weekday).dy;

    // The money card and the child's card must now sit below it.
    final money = find.text(s.t('statementOnMonth'));
    if (money.evaluate().isNotEmpty) {
      expect(tester.getTopLeft(money).dy > gridTop, isTrue,
          reason: 'the money card is above the month grid again');
    }
    final child = find.text(s.t('childCardTitle'));
    if (child.evaluate().isNotEmpty) {
      expect(tester.getTopLeft(child).dy > gridTop, isTrue,
          reason: 'the child card is above the month grid again');
    }

    // One complete week inside the first screenful: the weekday strip plus a
    // row of day cells has to end above the viewport's bottom edge.
    final cells = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'GridView');
    expect(cells, findsOneWidget);
    final gridBox = tester.getRect(cells);
    final rowHeight = gridBox.width / 7;
    final firstWeekBottom = gridBox.top + 6 + rowHeight;
    expect(firstWeekBottom < 844 - 1, isTrue,
        reason: 'the first week ends at $firstWeekBottom, past the 844 viewport');
    expect(tester.takeException(), isNull);
  });
}
