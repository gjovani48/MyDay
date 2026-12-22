import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_shell.dart';
import '../../../app/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../app/widgets/sunrise.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../l10n/l10n.dart';
import '../../settings/application/settings_providers.dart';
import '../../templates/application/template_providers.dart';
import '../../templates/presentation/template_picker_screen.dart';
import '../application/entries_providers.dart';
import '../data/entry.dart';
import 'taped_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = ref.watch(clockProvider)();
    final recent = ref.watch(recentEntriesProvider);
    final week = weekOf(now, MaterialLocalizations.of(context).firstDayOfWeekIndex);
    final thisWeek = ref.watch(weekEntriesProvider(week.first)).value ?? const <Entry>[];

    return Scaffold(
      body: DotGridPaper(
        child: ListView(
          padding: EdgeInsets.only(
            top: MediaQuery.paddingOf(context).top,
            bottom: navBarInset(context),
          ),
          children: [
            _Padded(child: _Header(now: now)),
            const SizedBox(height: 18),
            _Padded(
              child: _WeekCard(
                now: now,
                week: week,
                written: {for (final e in thisWeek) toDayKey(e.entryDate)},
              ),
            ),
            const SizedBox(height: Space.lg),
            ...switch (recent) {
              AsyncData(value: final list) when list.isEmpty => const [_EmptyHome()],
              AsyncData(value: final list) => [
                _Padded(
                  child: _SectionTitle(
                    l10n.recentPages,
                    trailing: TextButton.icon(
                      onPressed: () => context.go(Routes.journal),
                      iconAlignment: IconAlignment.end,
                      icon: const Icon(Icons.arrow_forward_rounded, size: 16),
                      label: Text(l10n.seeAll, style: context.text.labelMedium),
                    ),
                  ),
                ),
                _RecentPages(entries: list),
              ],
              AsyncError() => [_Padded(child: Text(l10n.loadError))],
              _ => const <Widget>[],
            },
            const SizedBox(height: Space.lg),
            _Padded(
              child: _TodaysPages(
                today: now,
                written: [
                  for (final e in thisWeek)
                    if (isSameDay(e.entryDate, now)) e,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.screen),
    child: child,
  );
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title, {this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(title, style: context.text.titleMedium)),
      ?trailing,
    ],
  );
}

class _Header extends ConsumerWidget {
  const _Header({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final name = ref.watch(displayNameProvider).value ?? '';
    final greeting = switch (now.hour) {
      < 12 => l10n.greetingMorning,
      < 18 => l10n.greetingAfternoon,
      _ => l10n.greetingEvening,
    };
    final sun = Icon(
      now.hour < 18 ? Icons.wb_sunny_outlined : Icons.nightlight_outlined,
      color: colors.honey,
      size: 30,
    );

    final locale = Localizations.localeOf(context).toString();
    final pages = ref.watch(pageNumbersProvider).value?.length ?? 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DateRibbon(
              top: DateFormat.E(locale).format(now).toUpperCase(),
              middle: '${now.day}',
              bottom: DateFormat.MMM(locale).format(now).toUpperCase(),
              semanticLabel: DateFormat.MMMMEEEEd(locale).format(now),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(top: Space.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dayNumber(dayOfYear(now)),
                      style: scribbleStyle(colors.scribble, weight: FontWeight.w700),
                    ),
                    Text(
                      pages == 0 ? l10n.storyStartsToday : l10n.pageOfStory(pages),
                      style: context.text.labelSmall?.weight(FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
            _SunAvatar(name: name),
          ],
        ),
        const SizedBox(height: Space.md),
        if (name.isNotEmpty)
          Text(
            '$greeting,',
            style: context.text.headlineSmall?.copyWith(fontSize: 24).weight(FontWeight.w500),
          ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Space.sm,
          children: [
            Text(
              name.isEmpty ? greeting : name,
              style: name.isEmpty
                  ? context.text.displaySmall
                  : context.text.displaySmall?.copyWith(fontSize: 40, height: 1.1),
            ),
            sun,
          ],
        ),
        const SizedBox(height: Space.xs),
        Text(l10n.tagline, style: context.text.bodySmall),
      ],
    );
  }
}

/// Days written this week, and the sunrise arc.
class _WeekCard extends ConsumerWidget {
  const _WeekCard({required this.now, required this.week, required this.written});

  final DateTime now;
  final List<DateTime> week;

  /// Day keys with a page.
  final Set<String> written;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colors = context.colors;
    final streak = ref.watch(streakProvider).value ?? 0;
    final days = [
      for (final day in week)
        written.contains(toDayKey(day))
            ? SunriseDay.written
            : isSameDay(day, now)
            ? SunriseDay.today
            : SunriseDay.open,
    ];
    final count = days.where((d) => d == SunriseDay.written).length;
    final caption = switch ((streak, count)) {
      (>= 2, _) => l10n.streakDays(streak),
      (_, > 0) => l10n.weekRising,
      _ => l10n.weekNotStarted,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: colors.line),
      ),
      child: InkWell(
        onTap: () => context.go(Routes.journal),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.lg, Space.lg),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.thisWeek,
                      style: scribbleStyle(colors.mutedInk, weight: FontWeight.w700),
                    ),
                    Semantics(
                      label: l10n.weekSemantics(count),
                      excludeSemantics: true,
                      child: Text.rich(
                        TextSpan(
                          text: '$count ',
                          style: context.text.displaySmall?.copyWith(fontSize: 30),
                          children: [
                            TextSpan(
                              text: l10n.ofSevenDays,
                              style: context.text.titleMedium
                                  ?.copyWith(color: colors.mutedInk)
                                  .weight(FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Text(
                      caption,
                      style: context.text.labelMedium?.copyWith(fontSize: 13, color: colors.sage),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              ExcludeSemantics(child: SunriseArc(days: days)),
            ],
          ),
        ),
      ),
    );
  }
}

/// The profile button: the name's first letter, or a person, in a charcoal
/// circle under a rising sun's rays.
class _SunAvatar extends StatelessWidget {
  const _SunAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return SizedBox.square(
      dimension: 58,
      child: Stack(
        children: [
          Positioned.fill(
            child: ExcludeSemantics(child: CustomPaint(painter: _RaysPainter(colors.honey))),
          ),
          Positioned(
            left: 5,
            top: 8,
            child: IconButton(
              tooltip: context.l10n.tabProfile,
              onPressed: () => context.go(Routes.profile),
              style: IconButton.styleFrom(
                backgroundColor: colors.charcoal,
                foregroundColor: colors.onCharcoal,
                fixedSize: const Size.square(kTouchTarget),
                side: BorderSide(color: colors.paper, width: 3),
              ),
              icon: name.isEmpty
                  ? const Icon(Icons.person_outline_rounded)
                  : Text(
                      name.characters.first.toUpperCase(),
                      style: context.text.titleMedium?.copyWith(color: colors.onCharcoal),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RaysPainter extends CustomPainter {
  const _RaysPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, 32);
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (final degrees in const [-144, -117, -90, -63, -36]) {
      final direction = Offset.fromDirection(degrees * pi / 180);
      canvas.drawLine(center + direction * 27, center + direction * 32, paint);
    }
  }

  @override
  bool shouldRepaint(_RaysPainter old) => old.color != color;
}

class _RecentPages extends ConsumerWidget {
  const _RecentPages({required this.entries});

  final List<Entry> entries;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final numbers = ref.watch(pageNumbersProvider).value ?? const {};
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      // Room for the tape, the tilt and the shadow.
      padding: const EdgeInsets.fromLTRB(22, Space.md, 22, Space.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, entry) in entries.indexed)
            Padding(
              padding: EdgeInsets.only(left: i == 0 ? 0 : 14),
              child: TapedCard(
                entry: entry,
                pageNumber: numbers[entry.id],
                tilt: const [-0.026, 0.026, -0.017][i % 3],
                onTap: () => openEntry(context, entry.id),
              ),
            ),
        ],
      ),
    );
  }
}

/// Three everyday pages to write, ticked once today has one.
class _TodaysPages extends ConsumerWidget {
  const _TodaysPages({required this.today, required this.written});

  final DateTime today;
  final List<Entry> written;

  static const _ids = ['morning-pages', 'gratitude', 'evening-reflection'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final rows = [
      for (final id in _ids)
        if (ref.watch(templateProvider(id)) case final template?)
          (template, written.where((e) => e.templateId == id).firstOrNull),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();

    return Column(
      children: [
        _SectionTitle(
          l10n.todaysPages,
          trailing: Text(
            l10n.progressOf(rows.where((r) => r.$2 != null).length, rows.length),
            style: context.text.bodySmall,
          ),
        ),
        const SizedBox(height: Space.xs),
        for (final (i, (template, entry)) in rows.indexed) ...[
          if (i > 0) const Divider(),
          _CheckRow(
            title: template.name,
            subtitle: entry == null
                ? templateGroupLabel(l10n, template.group)
                : l10n.writtenAt(
                    templateGroupLabel(l10n, template.group),
                    DateFormat.jm(locale).format(entry.createdAt),
                  ),
            done: entry != null,
            onTap: () => entry == null
                ? openPage(context, date: today, templateId: template.id)
                : openEntry(context, entry.id),
          ),
        ],
      ],
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.title,
    required this.subtitle,
    required this.done,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool done;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return MergeSemantics(
      child: Semantics(
        button: true,
        checked: done,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? colors.charcoal : null,
                    border: done ? null : Border.all(color: colors.mutedInk, width: 1.5),
                  ),
                  child: done
                      ? Icon(Icons.check_rounded, size: 17, color: colors.onCharcoal)
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: context.text.labelMedium?.copyWith(
                          fontSize: 15,
                          color: done ? colors.mutedInk : null,
                          decoration: done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      Text(subtitle, style: context.text.labelSmall),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, size: 20, color: colors.mutedInk),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyHome extends StatelessWidget {
  const _EmptyHome();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return _Padded(
      child: Column(
        children: [
          const SizedBox(height: Space.sm),
          const ExcludeSemantics(child: MyDayLogo()),
          const SizedBox(height: Space.lg),
          Text(l10n.homeEmptyTitle, style: context.text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: Space.xs),
          Text(l10n.homeEmptyBody, style: context.text.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: Space.lg),
          FilledButton(onPressed: () => openNewEntry(context), child: Text(l10n.startWriting)),
          const SizedBox(height: Space.sm),
        ],
      ),
    );
  }
}
