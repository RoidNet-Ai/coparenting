import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../core/theme.dart';
import '../data/store.dart';
import '../ui/record_editor.dart';
import '../ui/widgets.dart';

/// The month at a glance: recorded days, handovers and shared costs on one
/// calendar, because a co-parenting argument is almost always about a date.
class SignaturePage extends StatefulWidget {
  const SignaturePage({super.key});

  @override
  State<SignaturePage> createState() => _MonthGridState();
}

class _MonthGridState extends State<SignaturePage> {
  late DateTime _month = DateTime(DateTime.now().year, DateTime.now().month);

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
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 160),
        children: [
          PageHeader(
            kicker: c.spec.name(arabic),
            title: s.t('monthGrid'),
            trailing: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const StatementPage()),
              ),
              icon: const Icon(Icons.receipt_long, size: 18),
              label: Text(s.t('statement')),
            ),
          ),
          const SizedBox(height: 6),
          Text(s.t('monthGridBody'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month - 1),
                ),
                icon: const Icon(Icons.chevron_left),
              ),
              Text(formatDate(first, arabic).split(' ').skip(1).join(' '),
                  style: theme.textTheme.titleLarge),
              IconButton(
                onPressed: () => setState(
                  () => _month = DateTime(_month.year, _month.month + 1),
                ),
                icon: const Icon(Icons.chevron_right),
              ),
              const Spacer(),
              Figure(
                value: formatAmount(monthTotal, c.currency),
                label: s.t('sharedThisMonth'),
                size: 18,
              ),
            ],
          ),
          if (monthParts.length > 1)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                s.t('monthReconcile', {
                  'parts': monthParts
                      .map((v) => formatAmount(v, c.currency))
                      .join(' + '),
                  'total': formatAmount(monthTotal, c.currency),
                }),
                style: theme.textTheme.bodySmall,
              ),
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
                    final isToday = DateTime.now().year == _month.year &&
                        DateTime.now().month == _month.month &&
                        DateTime.now().day == day;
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
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              Pill(text: s.t('legendMine'), tone: PillTone.primary),
              Pill(text: s.t('legendTheirs'), tone: PillTone.quiet),
              Pill(text: s.t('legendHandover'), tone: PillTone.accent),
            ],
          ),
        ],
      ),
    );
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
                  '${entry['kind'] ?? ''} · ${formatAmount(c.amountOf(entry), c.currency)}',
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
    final today = DateTime.now();
    final expenses = c.sortedRecords.where((r) {
      if ('${r['kind'] ?? ''}' != 'expense') return false;
      final d = parseDate(r[c.spec.record.dateField]);
      return d != null && d.year == today.year && d.month == today.month;
    }).toList();

    num paidBy(String who) => expenses
        .where((r) => '${r['parent'] ?? ''}' == who)
        .fold<num>(0, (sum, r) => sum + c.amountOf(r));
    final mine = paidBy('me');
    final theirs = paidBy('other');
    final shared = paidBy('shared');
    final unsettledMine = expenses
        .where((r) => '${r['parent'] ?? ''}' == 'me' && r['settled'] != true)
        .fold<num>(0, (sum, r) => sum + c.amountOf(r));
    final unsettledTheirs = expenses
        .where((r) => '${r['parent'] ?? ''}' == 'other' && r['settled'] != true)
        .fold<num>(0, (sum, r) => sum + c.amountOf(r));
    final net = (unsettledMine - unsettledTheirs) / 2;

    return Scaffold(
      appBar: AppBar(title: Text(s.t('statementTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 160),
        children: [
          Text(
            '${(arabic ? monthsAr : monthsEn)[today.month - 1]} ${today.year}',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: 14),
          SectionCard(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Figure(
                        value: formatAmount(mine, c.currency),
                        label: s.t('paidByMe'),
                        size: 22,
                      ),
                    ),
                    Expanded(
                      child: Figure(
                        value: formatAmount(theirs, c.currency),
                        label: s.t('paidByOther'),
                        size: 22,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Figure(
                  value: formatAmount(net.abs(), c.currency),
                  label: net >= 0 ? s.t('owedToYou') : s.t('youOwe'),
                  size: 26,
                  color: p.primary,
                ),
                const SizedBox(height: 8),
                Text(s.t('halfNote'), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (shared > 0) ...[
            const SizedBox(height: 8),
            Text(
              '${s.t('sharedPot')}: ${formatAmount(shared, c.currency)}',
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
                              '${formatDate(parseDate(r[c.spec.record.dateField]) ?? today, arabic)} · ${s.t('payer_${r['parent'] ?? 'shared'}')}',
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(formatAmount(c.amountOf(r), c.currency),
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
    );
  }
}
