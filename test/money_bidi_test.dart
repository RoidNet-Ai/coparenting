import 'package:flutter_test/flutter_test.dart';

import 'package:coparenting/data/store.dart';

/// An amount is one left-to-right unit: symbol, then digits. In an Arabic
/// paragraph the neutral symbol and the digits reorder around each other, so a
/// frame reads "5,950$" with the symbol on the wrong side and no space. The
/// isolate keeps the amount as written; this asserts the string, because a
/// render can look plausible while being wrong.
void main() {
  test('an amount keeps its order in Arabic', () {
    expect(formatAmount(5950, 'USD'), r'$5,950');
    expect(formatAmount(5950, 'USD', arabic: true), '\u2068\$5,950\u2069');
    expect(formatAmount(-1200, 'USD', arabic: true), '\u2068-\$1,200\u2069');
    // A code with no symbol keeps its space, and the isolate still holds.
    expect(formatAmount(400, 'SAR', arabic: true), '\u2068SAR 400\u2069');
  });
}
