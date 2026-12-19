import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:coparenting/app.dart';
import 'package:coparenting/core/theme.dart';
import 'package:coparenting/data/store.dart';
import 'package:coparenting/ui/profile_page.dart';

/// The page of facts that belong to the child rather than to one entry. It has
/// to open cold, take an answer, keep it after a restart, and turn into a
/// message someone else can act on - that last part is the whole reason the
/// page exists.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('a fact is typed once, kept, and copies as a message',
      (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({'language': 'en'});
    final controller = await AppController.load();
    final profile = controller.spec.profile;
    expect(profile, isNotNull, reason: 'this app should carry a profile');
    expect(profile!.fields.length, greaterThanOrEqualTo(20),
        reason: 'a profile with a handful of fields is not worth a page');
    final field = profile.fields.first;

    await tester.pumpWidget(AppScope(
      controller: controller,
      child: MaterialApp(
        theme: AppTheme.build(controller.spec, Brightness.light),
        home: const ProfilePage(),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);

    // An empty field shows what belongs in it, so the page teaches the answer
    // instead of repeating "not filled in" down the screen.
    expect(find.text(field.hint(false)), findsWidgets);

    // The pencil on the row is the hit target the person actually taps.
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'Al Noor Primary');
    await tester.tap(find.text(controller.strings.t('save')));
    await tester.pump(const Duration(milliseconds: 400));

    expect(controller.profileValue(field.id), 'Al Noor Primary');
    expect(find.text('Al Noor Primary'), findsWidgets);
    expect(tester.takeException(), isNull);

    // The page as a message: the label and the answer, and nothing empty.
    final text = profileAsText(controller, profile);
    expect(text, contains('Al Noor Primary'));
    expect(text, contains(field.label(false)));
    expect(text, isNot(contains(controller.strings.t('notFilled'))));

    // A restart reads it back from the store rather than from memory.
    final again = await AppController.load();
    expect(again.profileValue(field.id), 'Al Noor Primary');
  });
}
