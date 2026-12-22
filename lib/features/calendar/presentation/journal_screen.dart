import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_shell.dart';
import '../../../app/routes.dart';
import '../../../app/theme/app_theme.dart';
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

    final pages = ref.watch(pageNumbersProvider).value?.length ?? 0;

    return Scaffold(
      body: DotGridPaper(
        child: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top,
            bottom: navBarInset(context),
          ),
          children: [
            Padding(
              padding: const EdgeInsets.only(left: Space.screen, right: Space.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(top: Space.md),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            label: l10n.journalVolumeSemantics(pages),
                            excludeSemantics: true,
                            child: Text(
                              l10n.journalVolume('${_selected.year}', pages),
                              style: context.text.labelSmall
                                  ?.copyWith(fontSize: 11, letterSpacing: 3)
                                  .weight(FontWeight.w800),
                            ),
                          ),
                          const SizedBox(height: Space.xs),
                          Text(l10n.tabJournal, style: context.text.headlineSmall),
                          const SizedBox(height: Space.xs),
                          const ExcludeSemantics(child: _StitchLine()),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(top: Space.md, right: Space.sm),
                    child: CircleButton(
                      icon: Icons.search_rounded,
                      tooltip: l10n.search,
                      onPressed: () => context.push(Routes.search),
                    ),
                  ),
                  DateRibbon(
                    top: '${_selected.year}',
                    middle: DateFormat.MMM(locale).format(_selected),
                    bottom: l10n.monthRibbon,
                    semanticLabel: l10n.openMonthNamed(DateFormat.MMMM(locale).format(_selected)),
                    onTap: _openMonth,
                  ),
                ],
              ),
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

/// A dashed honey line under the title, like stitching.
class _StitchLine extends StatelessWidget {
  const _StitchLine();

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size(120, 8), painter: _StitchPainter(context.colors.honey));
}

class _StitchPainter extends CustomPainter {
  const _StitchPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final y = size.height / 2;
    for (var x = 2.0; x < size.width - 2; x += 11) {
      canvas.drawLine(Offset(x, y), Offset(x + 6, y), paint);
    }
  }

  @override
  bool shouldRepaint(_StitchPainter old) => old.color != color;
}
