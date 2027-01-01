import 'package:flutter_test/flutter_test.dart';

import 'package:coparenting/core/l10n.dart';

/// A number is a left-to-right run inside a right-to-left sentence, and a bare
/// integer was the one kind the guard never touched: the pattern required a
/// separator, so "395" and "45" went into the Arabic paragraph unwrapped and
/// moved next to the punctuation around them.
///
/// This fails on that pattern: with the separator required, the bare integer
/// below comes back with no isolate around it.
void main() {
  const lri = '\u2066';
  const pdi = '\u2069';

  test('a bare integer keeps its order inside an Arabic sentence', () {
    final ar = L('ar', const {});
    final line = ar.d('المجموع 395 والباقي 45.');
    expect(line, contains('${lri}395$pdi'));
    expect(line, contains('${lri}45$pdi'));
  });

  test('a number with a separator stays one run', () {
    final ar = L('ar', const {});
    expect(ar.d('المبلغ 122.50 من 395.'), contains('${lri}122.50$pdi'));
    expect(ar.d('التاريخ 2026-12-01.'), contains('${lri}2026-12-01$pdi'));
  });

  test('English is left exactly as it was written', () {
    final en = L('en', const {});
    expect(en.d('Total 395 and 45.'), 'Total 395 and 45.');
  });
}
