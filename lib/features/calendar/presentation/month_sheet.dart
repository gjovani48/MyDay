import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../l10n/l10n.dart';
import '../../entries/application/entries_providers.dart';
import '../../entries/data/entry.dart';

/// Shows a month with a dot on every day that has a page. Returns the day
/// tapped, or null if dismissed.
Future<DateTime?> showMonthSheet(BuildContext context, {required DateTime selected}) =>
    showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      // Over the nav bar, not behind it.
      useRootNavigator: true,
      builder: (_) => _MonthSheet(selected: selected),
    );

class _MonthSheet extends ConsumerStatefulWidget {
  const _MonthSheet({required this.selected});

  final DateTime selected;

  @override
  ConsumerState<_MonthSheet> createState() => _MonthSheetState();
}

class _MonthSheetState extends ConsumerState<_MonthSheet> {
  late var _month = DateTime(widget.selected.year, widget.selected.month);

  void _changeMonth(int delta) =>
      setState(() => _month = DateTime(_month.year, _month.month + delta));

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final entries = ref.watch(monthEntriesProvider(_month)).value ?? const <Entry>[];
    final countByDay = <String, int>{};
    for (final e in entries) {
      countByDay.update(toDayKey(e.entryDate), (n) => n + 1, ifAbsent: () => 1);
    }

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    DateFormat.yMMMM(locale).format(_month),
                    style: context.text.titleMedium,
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
              today: dateOnly(ref.watch(clockProvider)()),
              selected: widget.selected,
              countByDay: countByDay,
              onSelect: (day) => Navigator.pop(context, day),
            ),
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
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected ? colors.charcoal : null,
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
                            color: isSelected ? colors.honey : colors.sage,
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
