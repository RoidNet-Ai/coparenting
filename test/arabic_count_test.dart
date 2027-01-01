import 'package:flutter_test/flutter_test.dart';

import 'package:coparenting/core/l10n.dart';

/// A counted noun in Arabic follows the number, and the rule is not optional:
/// 3 to 10 takes the plural (خطوات), 11 and up takes the singular (خطوةً), and
/// 1 and 2 have their own forms. The kit printed "7 من 7 خطوة" on a store frame
/// in Arabic, which is the language most of the customers read.
void main() {
  test('the step count follows the number in Arabic', () {
    final ar = L('ar', baseStrings['ar']!);
    String steps(int total) =>
        ar.tn('stepsDone', total, {'done': '$total', 'total': '$total'});

    // The digit runs are isolated now, so the marks are stripped before the
    // comparison: this test is about the noun that follows the number.
    String plain(String v) => v.replaceAll(RegExp('[\u200e\u200f\u202a-\u202e\u2066-\u2069]'), '');
    expect(plain(steps(1)), '1 من 1 خطوة');
    expect(plain(steps(2)), '2 من 2 خطوتين');
    expect(plain(steps(7)), '7 من 7 خطوات');
    expect(plain(steps(10)), '10 من 10 خطوات');
    expect(plain(steps(11)), '11 من 11 خطوةً');
    expect(plain(steps(41)), '41 من 41 خطوةً');

    final en = L('en', baseStrings['en']!);
    expect(en.tn('stepsDone', 7, {'done': '3', 'total': '7'}), '3 of 7 steps');
    expect(en.tn('stepsDone', 1, {'done': '0', 'total': '1'}), '0 of 1 step');
  });
}
