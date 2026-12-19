import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget fab() => MaterialApp(
      home: Scaffold(
        backgroundColor: const Color(0xFFF6F3F0),
        floatingActionButton: FloatingActionButton.extended(
          elevation: 6,
          onPressed: () {},
          icon: const Icon(Icons.add),
          label: const Text('Add'),
        ),
        body: const SizedBox.shrink(),
      ),
    );

void main() {
  testWidgets('shadow flag control, fresh paint each time', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 260 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    for (final disabled in [true, false]) {
      // Tear the tree down first: the flag is read at paint time, and a
      // rebuilt-but-identical tree can reuse the layer that was already
      // painted, which would compare the flag against itself.
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      debugDisableShadows = disabled;
      await tester.pumpWidget(fab());
      await tester.pump(const Duration(milliseconds: 200));
      expect(debugDisableShadows, disabled);
      await expectLater(find.byType(MaterialApp),
          matchesGoldenFile('shots/fab2_$disabled.png'));
    }
    debugDisableShadows = true;
  });
}
