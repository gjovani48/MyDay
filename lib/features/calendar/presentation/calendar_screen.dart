import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../l10n/l10n.dart';
import '../../entries/application/entries_providers.dart';
import '../../entries/data/entry.dart';
import '../../entries/presentation/entry_card.dart';

/// A month grid with a dot on every day that has a page. Tapping a day
/// shows its pages below.
class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  late DateTime _month;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final today = dateOnly(ref.read(clockProvider)());
    _month = DateTime(today.year, today.month);
    _selected = today;
  }

  void _changeMonth(int delta) => setState(() {
    _month = DateTime(_month.year, _month.month + delta);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final today = dateOnly(ref.watch(clockProvider)());
    final entries = ref.watch(monthEntriesProvider(_month)).value ?? const <Entry>[];

    final countByDay = <String, int>{};
    for (final e in entries) {
      final key = toDayKey(e.entryDate);
      countByDay[key] = (countByDay[key] ?? 0) + 1;
    }
    final selectedEntries = entries.where((e) => isSameDay(e.entryDate, _selected)).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final canWriteForSelected = !_selected.isAfter(today);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.screen, Space.xxl),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(locale).format(_month),
                    style: context.text.headlineSmall,
                  ),
                ),
                IconButton(
                  tooltip: l10n.previousMonth,
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => _changeMonth(-1),
                ),
                IconButton(
                  tooltip: l10n.nextMonth,
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: () => _changeMonth(1),
                ),
              ],
            ),
            const SizedBox(height: Space.md),
            MonthGrid(
              month: _month,
              today: today,
              selected: _selected,
              countByDay: countByDay,
              onSelect: (day) => setState(() => _selected = day),
            ),
            const SizedBox(height: Space.xl),
            Text(
              DateFormat.MMMMEEEEd(locale).format(_selected),
              style: context.text.titleMedium,
            ),
            const SizedBox(height: Space.md),
            if (selectedEntries.isEmpty)
              Text(l10n.nothingWrittenThisDay, style: context.text.bodySmall)
            else
              for (final entry in selectedEntries)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.md),
                  child: EntryCard(entry: entry, onTap: () => openEntry(context, entry.id)),
                ),
            if (canWriteForSelected) ...[
              const SizedBox(height: Space.md),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => openNewEntry(context, date: _selected),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.writeAboutThisDay),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Seven columns of days. Weeks start on the locale's first day of week.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.month,
    required this.today,
    required this.selected,
    required this.countByDay,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime today;
  final DateTime selected;

  /// Number of pages per `YYYY-MM-DD`.
  final Map<String, int> countByDay;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final material = MaterialLocalizations.of(context);
    final firstDayOfWeek = material.firstDayOfWeekIndex; // 0 = Sunday
    final daysInMonth = DateUtils.getDaysInMonth(month.year, month.month);
    final leading = (DateTime(month.year, month.month).weekday % 7 - firstDayOfWeek) % 7;
    final weekdayNames = [
      for (var i = 0; i < 7; i++) material.narrowWeekdays[(firstDayOfWeek + i) % 7],
    ];

    return Column(
      children: [
        Row(
          children: [
            for (final name in weekdayNames)
              Expanded(
                child: ExcludeSemantics(
                  child: Center(child: Text(name, style: context.text.labelSmall)),
                ),
              ),
          ],
        ),
        const SizedBox(height: Space.sm),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (var i = 0; i < leading; i++) const SizedBox.shrink(),
            for (var d = 1; d <= daysInMonth; d++)
              _DayCell(
                day: DateTime(month.year, month.month, d),
                isToday: isSameDay(DateTime(month.year, month.month, d), today),
                isSelected: isSameDay(DateTime(month.year, month.month, d), selected),
                count: countByDay[toDayKey(DateTime(month.year, month.month, d))] ?? 0,
                onTap: onSelect,
              ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.count,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final int count;
  final ValueChanged<DateTime> onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final onPrimary = Theme.of(context).colorScheme.onPrimary;
    final label = [
      DateFormat.MMMMEEEEd(locale).format(day),
      if (isToday) l10n.today,
      l10n.dayPageCount(count),
    ].join(', ');

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      child: InkResponse(
        onTap: () => onTap(day),
        radius: 24,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? colors.coral : null,
              // A honey ring marks today.
              border: isToday ? Border.all(color: colors.honey, width: 2) : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '${day.day}',
                  style: context.text.labelMedium?.copyWith(
                    color: isSelected ? onPrimary : colors.ink,
                    height: 1.1,
                  ),
                ),
                // One dot per page, up to three.
                SizedBox(
                  height: 6,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var i = 0; i < count.clamp(0, 3); i++)
                        Container(
                          width: 4,
                          height: 4,
                          margin: const EdgeInsets.symmetric(horizontal: 1),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isSelected ? onPrimary : colors.coral,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
