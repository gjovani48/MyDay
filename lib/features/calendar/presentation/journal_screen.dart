import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_shell.dart';
import '../../../app/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../l10n/l10n.dart';
import '../../entries/application/entries_providers.dart';
import '../../entries/data/entry.dart';
import 'month_sheet.dart';
import 'timeline.dart';
import 'week_strip.dart';

/// Looking back: a week of days, and the chosen day's pages on a timeline.
class JournalScreen extends ConsumerStatefulWidget {
  const JournalScreen({super.key});

  @override
  ConsumerState<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends ConsumerState<JournalScreen> {
  late DateTime _selected = dateOnly(ref.read(clockProvider)());

  void _moveWeek(int weeks) => setState(
    () => _selected = DateTime(_selected.year, _selected.month, _selected.day + 7 * weeks),
  );

  Future<void> _openMonth() async {
    final day = await showMonthSheet(context, selected: _selected);
    if (day != null && mounted) setState(() => _selected = day);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final today = dateOnly(ref.watch(clockProvider)());
    final week = weekOf(_selected, MaterialLocalizations.of(context).firstDayOfWeekIndex);
    final async = ref.watch(weekEntriesProvider(week.first));
    final entries = async.value ?? const <Entry>[];
    final dayEntries = [
      for (final e in entries)
        if (isSameDay(e.entryDate, _selected)) e,
    ]..sort((a, b) => a.createdAt.compareTo(b.createdAt));

    final pagesThisYear = ref.watch(yearPageCountProvider(today.year)).value ?? 0;

    return Scaffold(
      body: DotGridPaper(
        child: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top + Space.sm,
            bottom: navBarInset(context),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: Space.screen, right: Space.xs),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.tabJournal,
                      style: context.text.headlineSmall?.copyWith(fontSize: 28),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search_rounded, size: 22),
                    tooltip: l10n.search,
                    onPressed: () => context.push(Routes.search),
                  ),
                  IconButton(
                    icon: const Icon(Icons.calendar_month_outlined, size: 22),
                    tooltip: l10n.openMonth,
                    onPressed: _openMonth,
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screen),
              child: SunriseCaption(l10n.pagesThisYear(pagesThisYear)),
            ),
            const SizedBox(height: Space.md),
            Padding(
              padding: const EdgeInsets.only(left: Space.sm, right: Space.xl),
              child: Row(
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _openMonth,
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 20),
                        label: Text(
                          DateFormat.yMMMM(locale).format(_selected),
                          style: context.text.titleMedium,
                        ),
                      ),
                    ),
                  ),
                  // Praise only when there's a page to look at.
                  if (dayEntries.isNotEmpty) MarginNote(l10n.journalNote),
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
            WeekStrip(
              week: week,
              today: today,
              selected: _selected,
              written: {for (final e in entries) toDayKey(e.entryDate)},
              onSelect: (day) => setState(() => _selected = day),
              onMoveWeek: _moveWeek,
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.screen, Space.lg),
              child: Divider(),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.screen),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (async.hasError)
                    Text(l10n.loadError)
                  else if (dayEntries.isEmpty)
                    Text(l10n.nothingWrittenThisDay, style: context.text.bodySmall)
                  else
                    Timeline(entries: dayEntries),
                  if (!_selected.isAfter(today)) ...[
                    const SizedBox(height: Space.lg),
                    OutlinedButton.icon(
                      onPressed: () => openNewEntry(context, date: _selected),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(l10n.writeAboutThisDay),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
