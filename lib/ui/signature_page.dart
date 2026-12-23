import 'package:clock/clock.dart';
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/cost_split.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/store.dart';
import '../ui/profile_page.dart';
import '../ui/record_editor.dart';
import '../ui/widgets.dart';

/// "all of it is still open" when the whole amount is unsettled, so the same
/// figure does not appear twice in one clause ("of the $2,400 you paid, $2,400
/// is still open" reads like a mistake).
String openPhrase(int openCents, int paidCents, String currency, L s) =>
    openCents == paidCents && paidCents > 0
        ? s.t('statementAllOpen')
        : s.t('statementOpenPart', {
            'amount': formatAmount(openCents / 100, currency),
          });

/// The sentence that totals the month. Each of the three quantities is a term
/// only when the month has one: a month where one parent paid nothing does not
/// print "the other parent paid $0", and a month with no shared pot does not
/// name one. The terms the sentence does name add up to the total it prints.
String statementTotalSentence({
  required CostSplit split,
  required String currency,
  required L s,
  required bool arabic,
}) {
  String money(num v) => formatAmount(v, currency, arabic: arabic);
  final paidMine = split.mineCents > 0;
  final paidTheirs = split.theirsCents > 0;
  final hasPot = split.jointCents > 0;
  final String key;
  if (paidMine && paidTheirs) {
    key = hasPot ? 'statementReconcile' : 'statementReconcileNoPot';
  } else if (paidMine) {
    key = hasPot ? 'statementReconcileMinePot' : 'statementReconcileMineOnly';
  } else if (paidTheirs) {
    key = hasPot
        ? 'statementReconcileTheirsPot'
        : 'statementReconcileTheirsOnly';
  } else {
    key = 'statementReconcilePotOnly';
  }
  return s.t(key, {
    'mine': money(split.mineCents / 100),
    'theirs': money(split.theirsCents / 100),
    'pot': money(split.jointCents / 100),
    'total': money(split.totalCents / 100),
  });
}

/// The explanation of the balance, one clause per side. A side that paid
/// nothing, or whose spending is all settled, has no half to report, and its
/// clause says that in words: "of the $0 the other parent paid, $0 is still
/// open and half of it is $0" is three zeroes where the reader wanted one
/// number. A month where both sides paid keeps the shape it always had.
String statementBalanceSentence({
  required CostSplit split,
  required String currency,
  required L s,
  required bool arabic,
}) {
  String money(num v) => formatAmount(v, currency, arabic: arabic);
  final mineClause = split.mineCents == 0
      ? s.t('statementSideMineNone')
      : split.unsettledMineCents == 0
          ? s.t('statementSideMineSettled', {
              'mine': money(split.mineCents / 100),
            })
          : s.t('statementSideMineOpen', {
              'mine': money(split.mineCents / 100),
              'mineOpen': openPhrase(
                  split.unsettledMineCents, split.mineCents, currency, s),
              'mineHalf': money(split.myHalfCents / 100),
            });
  final theirsClause = split.theirsCents == 0
      ? s.t('statementSideTheirsNone')
      : split.unsettledTheirsCents == 0
          ? s.t('statementSideTheirsSettled', {
              'theirs': money(split.theirsCents / 100),
            })
          : s.t('statementSideTheirsOpen', {
              'theirs': money(split.theirsCents / 100),
              'theirsOpen': openPhrase(
                  split.unsettledTheirsCents, split.theirsCents, currency, s),
              'theirsHalf': money(split.theirHalfCents / 100),
            });
  // Nothing owed either way is already said by the figure's own label, so the
  // sentence does not close on "the balance: $0".
  if (split.balanceCents == 0) return '$mineClause $theirsClause';
  return '$mineClause $theirsClause '
      '${s.t('statementHalves', {'balance': money(split.balanceCents.abs() / 100)})}';
}

/// The month at a glance: recorded days, handovers and shared costs on one
/// calendar, because a co-parenting argument is almost always about a date.
class SignaturePage extends StatefulWidget {
  const SignaturePage({super.key});

  @override
  State<SignaturePage> createState() => _MonthGridState();
}

class _MonthGridState extends State<SignaturePage> {
  late DateTime _month = DateTime(clock.now().year, clock.now().month);

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    final first = DateTime(_month.year, _month.month, 1);
    final daysInMonth = DateTime(_month.year, _month.month + 1, 0).day;
    final leading = (first.weekday - 1) % 7;
    final byDay = <int, List<Map<String, dynamic>>>{};
    for (final r in c.records) {
      final d = parseDate(r[c.spec.record.dateField]);
      if (d == null || d.year != _month.year || d.month != _month.month) continue;
      byDay.putIfAbsent(d.day, () => []).add(r);
    }

    Color dayColor(List<Map<String, dynamic>> entries) {
      if (entries.any((e) => '${e['kind'] ?? ''}' == 'exchange')) return p.accent;
      if (entries.any((e) => '${e['parent'] ?? ''}' == 'me')) return p.primary;
      if (entries.any((e) => '${e['parent'] ?? ''}' == 'other')) return p.inkSoft;
      return p.cardDeep;
    }

    final monthRecords = c.records.where((r) {
      final d = parseDate(r[c.spec.record.dateField]);
      return d != null && d.year == _month.year && d.month == _month.month;
    }).toList();
    final monthTotal =
        monthRecords.fold<num>(0, (sum, r) => sum + c.amountOf(r));
    // The costs that add up to the month, in the order they were recorded,
    // so the figure above can be checked against the entries below.
    final monthParts = monthRecords
        .where((r) => c.amountOf(r) > 0)
        .map((r) => c.amountOf(r))
        .toList();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => const RecordEditorPage()),
        ),
        icon: const Icon(Icons.add),
        label: Text(s.t('addRecord')),
      ),
      body: fabSafeBody(ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          PageHeader(
            kicker: c.spec.name(arabic),
            title: s.t('tabSignature'),
            subtitle: s.t('monthGridBody'),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month - 1),
                ),
                icon: const Icon(Icons.chevron_left),
              ),
              // The month owns the row. It is the one thing this header has to
              // say, so it gets the whole width between the arrows and the
              // month's money moved down into the statement below.
              Expanded(
                child: Text(
                  formatDate(first, arabic).split(' ').skip(1).join(' '),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
              IconButton(
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month + 1),
                ),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              Pill(text: s.t('legendMine'), tone: PillTone.primary),
              Pill(text: s.t('legendTheirs'), tone: PillTone.quiet),
              Pill(text: s.t('legendHandover'), tone: PillTone.accent),
            ],
          ),
          const SizedBox(height: 10),
          SectionCard(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: [
                Row(
                  children: [
                    for (final label in s.t('weekdays').split(','))
                      Expanded(
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: p.inkSoft,
                            fontSize: 10,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: leading + daysInMonth,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    childAspectRatio: 1,
                    mainAxisSpacing: 4,
                    crossAxisSpacing: 4,
                  ),
                  itemBuilder: (context, index) {
                    if (index < leading) return const SizedBox.shrink();
                    final day = index - leading + 1;
                    final entries = byDay[day] ?? const [];
                    final isToday = clock.now().year == _month.year &&
                        clock.now().month == _month.month &&
                        clock.now().day == day;
                    return GestureDetector(
                      onTap: entries.isEmpty
                          ? null
                          : () => _openDay(context, c, day, entries),
                      child: Container(
                        decoration: BoxDecoration(
                          color: entries.isEmpty ? p.paper : dayColor(entries),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isToday ? p.accent : p.line,
                            width: isToday ? 2 : 1,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$day',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: entries.isEmpty ? p.inkSoft : p.ink,
                              fontWeight: entries.isEmpty
                                  ? FontWeight.w400
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (monthParts.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                // One LTR isolate around the whole formula: without it the
                // equals sign flips the run and the currency sign lands on the
                // wrong side of the total in Arabic.
                s.t('monthReconcile', {
                  'formula': bidiIsolated(
                    '${monthParts.map((v) => formatAmount(v, c.currency, arabic: c.arabic)).join(' + ')}'
                    ' = ${formatAmount(monthTotal, c.currency, arabic: c.arabic)}',
                  ),
                }),
                style: theme.textTheme.bodySmall,
              ),
            ),
          const SizedBox(height: 10),
          Builder(builder: (context) {
            // Who owes whom, for the month on screen, from the same records the
            // calendar above is drawing. Only unsettled costs move the balance:
            // a cost marked settled was already squared.
            final split = costSplit(
              monthRecords,
              kindField: 'kind',
              parentField: 'parent',
              amountField: c.spec.record.amountField,
              settledField: 'settled',
            );
            if (!split.hasAnything) return const SizedBox.shrink();
            final balance = split.balanceCents / 100;
            String openNote(int openCents) => openCents == 0
                ? s.t('settled')
                : s.t('statementOpenPart', {
                    'amount': formatAmount(openCents / 100, c.currency, arabic: c.arabic),
                  });
            // A ledger, not a paragraph: the balance, then the two sides that
            // make it, then the rule that produced it. The arithmetic is on
            // screen in the numbers; the sentence that explained it is gone.
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SectionCard(
                title: s.t('statementOnMonth'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Figure(
                      value: formatAmount(balance.abs(), c.currency, arabic: c.arabic),
                      label: split.even
                          ? s.t('statementEven')
                          : (balance > 0 ? s.t('owedToYou') : s.t('youOwe')),
                      size: 26,
                      color: split.even ? null : p.primary,
                    ),
                    const SizedBox(height: 14),
                    _LedgerLine(
                      label: s.t('paidByMe'),
                      amount: formatAmount(split.mineCents / 100, c.currency, arabic: c.arabic),
                      note: openNote(split.unsettledMineCents),
                    ),
                    const SizedBox(height: 10),
                    _LedgerLine(
                      label: s.t('paidByOther'),
                      amount: formatAmount(split.theirsCents / 100, c.currency, arabic: c.arabic),
                      note: openNote(split.unsettledTheirsCents),
                    ),
                    const SizedBox(height: 12),
                    Text(s.t('halfNote'), style: theme.textTheme.bodySmall),
                    const SizedBox(height: 2),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const StatementPage(),
                          ),
                        ),
                        icon: const Icon(Icons.receipt_long, size: 18),
                        label: Text(s.t('statement')),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (c.spec.profile != null)
            SectionCard(
              child: InkWell(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: p.primarySoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.badge_outlined, color: p.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(s.t('childCardTitle'),
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 2),
                          Text(s.t('childCardBody'),
                              style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right, color: p.inkSoft),
                  ],
                ),
              ),
            ),
          if (c.spec.profile != null) const SizedBox(height: 10),
        ],
      ),
    ));
  }

  Future<void> _openDay(
    BuildContext context,
    AppController c,
    int day,
    List<Map<String, dynamic>> entries,
  ) async {
    final s = c.strings;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: Text(
                formatDate(DateTime(_month.year, _month.month, day), c.arabic),
                style: Theme.of(context).textTheme.titleLarge,
              ),
            ),
            for (final entry in entries)
              ListTile(
                title: Text('${entry[c.spec.record.titleField] ?? ''}'),
                subtitle: Text(
                  [
                    c.spec.choiceText(
                        'kind', '${entry['kind'] ?? ''}', c.arabic),
                    formatAmount(c.amountOf(entry), c.currency, arabic: c.arabic),
                  ].where((part) => part.isNotEmpty).join(' · '),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecordEditorPage(record: entry),
                    ),
                  );
                },
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(s.t('close')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// The month's money, as a statement either parent could send: what each of
/// you paid, what half of the unsettled spending comes to, and which way the
/// difference runs. Half is the default split; the note under the figure says
/// so plainly, because a number nobody can explain is the thing that starts
/// the argument.
class StatementPage extends StatelessWidget {
  const StatementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppScope.of(context);
    final s = c.strings;
    final theme = Theme.of(context);
    final p = Palette.of(c.spec, theme.brightness);
    final arabic = c.arabic;

    const monthsEn = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    const monthsAr = [
      'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
      'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
    ];
    final today = clock.now();
    final expenses = c.sortedRecords.where((r) {
      if ('${r['kind'] ?? ''}' != 'expense') return false;
      final d = parseDate(r[c.spec.record.dateField]);
      return d != null && d.year == today.year && d.month == today.month;
    }).toList();

    // One pass over this month's costs, the same function the month screen
    // uses, so the two screens can never disagree about who owes whom.
    final split = costSplit(
      expenses,
      kindField: 'kind',
      parentField: 'parent',
      amountField: c.spec.record.amountField,
      settledField: 'settled',
    );
    final mine = split.mineCents / 100;
    final theirs = split.theirsCents / 100;
    final shared = split.jointCents / 100;
    final net = split.balanceCents / 100;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('statementTitle'))),
      body: fabSafeBody(ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Text(
            '${(arabic ? monthsAr : monthsEn)[today.month - 1]} ${today.year}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: formatAmount(mine, c.currency, arabic: c.arabic),
                        label: s.t('paidByMe'),
                        size: 22,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: formatAmount(theirs, c.currency, arabic: c.arabic),
                        label: s.t('paidByOther'),
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Figure(
                  value: formatAmount(net.abs(), c.currency, arabic: c.arabic),
                  label: split.even
                      ? s.t('statementEven')
                      : (net > 0 ? s.t('owedToYou') : s.t('youOwe')),
                  size: 26,
                  color: p.primary,
                ),
                const SizedBox(height: 8),
                if (split.hasAnything)
                  Text(
                    // Every term the total is made of, named. The sentence used
                    // to read "you paid X, the other parent paid Y: Z of shared
                    // costs" and X + Y did not make Z, because the shared pot
                    // was in the total and not in the sentence. A term the month
                    // does not have is not named either: a month with no pot
                    // does not print "$0 went into the shared pot", and a month
                    // where one parent paid nothing does not print "the other
                    // parent paid $0".
                    statementTotalSentence(
                      split: split,
                      currency: c.currency,
                      s: s,
                      arabic: c.arabic,
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                if (split.mineCents > 0 || split.theirsCents > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    statementBalanceSentence(
                      split: split,
                      currency: c.currency,
                      s: s,
                      arabic: c.arabic,
                    ),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (split.unsettledCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    s.tn('statementUnsettledCount', split.unsettledCount),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
                if (split.settledCount > 0) ...[
                  const SizedBox(height: 4),
                  Text(s.t('statementSettledNote'),
                      style: theme.textTheme.bodySmall),
                ],
              ],
            ),
          ),
          if (shared > 0) ...[
            const SizedBox(height: 8),
            Text(
              '${s.t('sharedPot')}: ${formatAmount(shared, c.currency, arabic: c.arabic)}',
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 16),
          if (expenses.isEmpty)
            SectionCard(
              child: EmptyState(
                title: s.t('noExpensesTitle'),
                body: s.t('noExpensesBody'),
                icon: Icons.receipt_long,
              ),
            )
          else
            for (final r in expenses) ...[
              SectionCard(
                child: InkWell(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RecordEditorPage(record: r),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${r[c.spec.record.titleField] ?? ''}',
                                style: theme.textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              [
                                formatDate(
                                    parseDate(r[c.spec.record.dateField]) ??
                                        today,
                                    arabic),
                                // The app's own words for who paid, falling
                                // back to the field's option label: the stored
                                // value is an id and an id never gets printed.
                                s.find('payer_${r['parent'] ?? 'shared'}') ??
                                    c.spec.choiceText('parent',
                                        '${r['parent'] ?? 'shared'}', arabic),
                              ].where((part) => part.isNotEmpty).join(' · '),
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(formatAmount(c.amountOf(r), c.currency, arabic: c.arabic),
                              style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Pill(
                            text: r['settled'] == true
                                ? s.t('settled')
                                : s.t('open'),
                            tone: r['settled'] == true
                                ? PillTone.quiet
                                : PillTone.accent,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    ));
  }
}


/// One side of the month's ledger: who paid, how much, and how much of it is
/// still open. The amount sits at the reading edge so the two lines line up
/// and the difference between them is visible without arithmetic.
class _LedgerLine extends StatelessWidget {
  const _LedgerLine({
    required this.label,
    required this.amount,
    required this.note,
  });
  final String label;
  final String amount;
  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(AppScope.of(context).spec, theme.brightness);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.titleSmall),
              const SizedBox(height: 2),
              Text(note, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          amount,
          style: theme.textTheme.titleMedium?.copyWith(color: p.ink),
        ),
      ],
    );
  }
}
