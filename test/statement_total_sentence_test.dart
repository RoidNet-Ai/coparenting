import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:coparenting/core/cost_split.dart';
import 'package:coparenting/core/l10n.dart';
import 'package:coparenting/data/store.dart';
import 'package:coparenting/ui/signature_page.dart';

/// The sentence that totals the month names the quantities the total is made
/// of. A quantity the month does not have used to be named anyway - "the other
/// parent paid $0" - which reads as a payment that happened. Each term is now
/// there only when the month has one, and the terms it does name always add up
/// to the total it prints.
void main() {
  final spec = jsonDecode(File('assets/spec.json').readAsStringSync())
      as Map<String, dynamic>;
  final specStrings = spec['strings'] as Map<String, dynamic>;
  Map<String, String> table(String code) => {
        ...baseStrings[code]!,
        for (final e in (specStrings[code] as Map).entries)
          e.key.toString(): e.value.toString(),
      };
  final en = L('en', table('en'));
  final ar = L('ar', table('ar'));

  String plain(String v) => v.replaceAll(
      RegExp('[\u200e\u200f\u202a-\u202e\u2066-\u2069]'), '');

  CostSplit split({
    int mine = 0,
    int theirs = 0,
    int joint = 0,
    int openMine = 0,
    int openTheirs = 0,
  }) =>
      CostSplit(
        mineCents: mine,
        theirsCents: theirs,
        jointCents: joint,
        unsettledMineCents: openMine,
        unsettledTheirsCents: openTheirs,
        unsettledCount: 0,
        settledCount: 0,
      );

  String money(num v, String code) =>
      plain(formatAmount(v, 'USD', arabic: code == 'ar'));

  String sentence(CostSplit c, L lang, String code) => plain(
        statementTotalSentence(
          split: c,
          currency: 'USD',
          s: lang,
          arabic: code == 'ar',
        ),
      );

  test('both parents and a pot: the sentence names all three terms', () {
    final c = split(mine: 10000, theirs: 3000, joint: 4500);
    expect(
      sentence(c, en, 'en'),
      'You paid ${money(100, 'en')}, the other parent paid ${money(30, 'en')}, '
      'and ${money(45, 'en')} went into the shared pot: ${money(175, 'en')} of '
      'shared costs.',
    );
    expect(
      sentence(c, ar, 'ar'),
      'دفعت ${money(100, 'ar')}، ودفع الطرف الآخر ${money(30, 'ar')}، وذهب '
      '${money(45, 'ar')} إلى الصندوق المشترك: ${money(175, 'ar')} من '
      'التكاليف المشتركة.',
    );
  });

  test('a parent who paid nothing is not named as paying zero', () {
    final cases = [
      split(mine: 10000), // only I paid
      split(theirs: 3000), // only the other parent paid
      split(mine: 10000, joint: 4500), // I paid and there is a pot
      split(theirs: 3000, joint: 4500), // the other paid and there is a pot
      split(joint: 4500), // nothing but the pot
    ];
    for (final code in ['en', 'ar']) {
      final lang = code == 'ar' ? ar : en;
      for (final c in cases) {
        final text = sentence(c, lang, code);
        expect(text.contains(money(0, code)), isFalse,
            reason: 'a zero figure reached the sentence: $text');
        for (final term in [c.mineCents, c.theirsCents, c.jointCents]) {
          if (term == 0) continue;
          expect(text.contains(money(term / 100, code)), isTrue,
              reason: 'the sentence does not name ${term / 100}: $text');
        }
        expect(text.contains(money(c.totalCents / 100, code)), isTrue,
            reason: 'the sentence does not print the total: $text');
      }
    }
  });

  test('the terms the sentence names add up to the total it prints', () {
    for (final code in ['en', 'ar']) {
      final lang = code == 'ar' ? ar : en;
      final c = split(mine: 12345, theirs: 6789, joint: 4500);
      final text = sentence(c, lang, code);
      final terms = [
        c.mineCents / 100,
        c.theirsCents / 100,
        c.jointCents / 100,
      ];
      expect(terms.fold<num>(0, (a, b) => a + b), c.totalCents / 100);
      for (final term in terms) {
        expect(text.contains(money(term, code)), isTrue,
            reason: 'term $term missing from: $text');
      }
    }
  });
}
