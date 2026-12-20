import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:coparenting/core/cost_split.dart';
import 'package:coparenting/core/l10n.dart';
import 'package:coparenting/data/store.dart';
import 'package:coparenting/ui/signature_page.dart';

/// The sentence under the figures explains the balance from what each side
/// paid. It used to explain a side that paid nothing with three zeroes in a
/// row - "of the $0 the other parent paid, $0 is still open and half of it is
/// $0" - and a side whose spending is all settled the same way. A side with
/// nothing to report now says so in words, in both languages; a month where
/// both sides paid keeps the wording it had; and a month where nothing is owed
/// does not close on a zero balance.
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

  /// The bidi marks the Arabic table wraps number runs in, so a test can read
  /// the words and the figures the reader sees.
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
        statementBalanceSentence(
          split: c,
          currency: 'USD',
          s: lang,
          arabic: code == 'ar',
        ),
      );

  test('a month where both sides paid keeps its wording', () {
    final c = split(
        mine: 300000, theirs: 240000, openMine: 180000, openTheirs: 240000);
    expect(
      sentence(c, en, 'en'),
      'Of the ${money(3000, 'en')} you paid, ${money(1800, 'en')} is still '
      'open and half of it is ${money(900, 'en')}. Of the '
      '${money(2400, 'en')} the other parent paid, all of it is still open '
      'and half of it is ${money(1200, 'en')}. The difference between those '
      'two halves is the balance: ${money(300, 'en')}.',
    );
    expect(
      sentence(c, ar, 'ar'),
      'من ${money(3000, 'ar')} الذي دفعته، ${money(1800, 'ar')} ما زال '
      'مفتوحاً ونصفه ${money(900, 'ar')}. ومن ${money(2400, 'ar')} الذي دفعه '
      'الطرف الآخر، كله ما زال مفتوحاً ونصفه ${money(1200, 'ar')}. الفرق بين '
      'النصفين هو الرصيد: ${money(300, 'ar')}.',
    );
  });

  test('a side that paid nothing says so, with no zero figure', () {
    for (final code in ['en', 'ar']) {
      final lang = code == 'ar' ? ar : en;
      final text = sentence(split(mine: 180000, openMine: 180000), lang, code);
      expect(text.contains(money(0, code)), isFalse,
          reason: 'a zero figure reached the sentence: $text');
      expect(text.contains(lang.t('statementSideTheirsNone')), isTrue,
          reason: 'the side that paid nothing is not named: $text');
      expect(text.contains(money(900, code)), isTrue,
          reason: 'the half and the balance are missing: $text');
    }
  });

  test('a side whose spending is all settled says so, with no zero figure', () {
    for (final code in ['en', 'ar']) {
      final lang = code == 'ar' ? ar : en;
      final text = sentence(
        split(mine: 120000, openMine: 0, theirs: 3000, openTheirs: 3000),
        lang,
        code,
      );
      expect(text.contains(money(0, code)), isFalse,
          reason: 'a zero figure reached the sentence: $text');
      expect(text.contains(lang.t('statementSideMineSettled').split('{').first.trim()),
          isTrue,
          reason: 'the settled side is not named: $text');
      expect(text.contains(money(15, code)), isTrue,
          reason: 'the other half and the balance are missing: $text');
    }
  });

  test('a month where nothing is owed does not close on a zero balance', () {
    for (final code in ['en', 'ar']) {
      final lang = code == 'ar' ? ar : en;
      final text = sentence(
        split(mine: 100000, openMine: 100000, theirs: 100000, openTheirs: 100000),
        lang,
        code,
      );
      expect(text.contains(money(0, code)), isFalse,
          reason: 'a zero figure reached the sentence: $text');
      expect(text.contains(lang.t('statementHalves').split('{').first.trim()),
          isFalse,
          reason: 'the balance sentence is still there at zero: $text');
      expect(text.contains(money(500, code)), isTrue,
          reason: 'the halves are missing: $text');
    }
  });
}
