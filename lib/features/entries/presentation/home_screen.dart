import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/clock.dart';
import '../../../l10n/l10n.dart';
import '../application/entries_providers.dart';
import 'entry_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final now = ref.watch(clockProvider)();
    final entries = ref.watch(recentEntriesProvider);
    final streak = ref.watch(streakProvider).value ?? 0;
    final locale = Localizations.localeOf(context).toString();

    final greeting = switch (now.hour) {
      < 12 => l10n.greetingMorning,
      < 18 => l10n.greetingAfternoon,
      _ => l10n.greetingEvening,
    };

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(Space.screen, Space.xl, Space.screen, Space.lg),
              sliver: SliverList.list(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(greeting, style: context.text.displaySmall),
                            const SizedBox(height: Space.xs),
                            Text(
                              DateFormat.MMMMEEEEd(locale).format(now),
                              style: context.text.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      if (streak > 0) _StreakChip(days: streak),
                    ],
                  ),
                  const SizedBox(height: Space.xl),
                  _TodayCard(onTap: () => openNewEntry(context)),
                  const SizedBox(height: Space.xl),
                ],
              ),
            ),
            ...entries.when(
              data: (list) => list.isEmpty
                  ? [const SliverToBoxAdapter(child: _EmptyHome())]
                  : [
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: Space.screen),
                        sliver: SliverToBoxAdapter(
                          child: Text(l10n.recentPages, style: context.text.titleMedium),
                        ),
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          Space.screen,
                          Space.md,
                          Space.screen,
                          Space.xxl,
                        ),
                        sliver: SliverList.separated(
                          itemCount: list.length,
                          separatorBuilder: (_, _) => const SizedBox(height: Space.md),
                          itemBuilder: (context, i) => EntryCard(
                            entry: list[i],
                            onTap: () => openEntry(context, list[i].id),
                          ),
                        ),
                      ),
                    ],
              loading: () => const [SliverToBoxAdapter(child: SizedBox.shrink())],
              error: (_, _) => [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(Space.screen),
                    child: Text(l10n.loadError),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakChip extends StatelessWidget {
  const _StreakChip({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm),
      decoration: BoxDecoration(
        color: colors.honey.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(Radii.button),
        border: Border.all(color: colors.honey),
      ),
      child: Text(
        '🔥 ${context.l10n.streakDays(days)}',
        style: context.text.labelSmall?.copyWith(color: colors.ink),
      ),
    );
  }
}

class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Material(
      color: colors.coral,
      borderRadius: BorderRadius.circular(Radii.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Space.xl),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.howWasYourDay,
                      style: context.text.headlineSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    Text(
                      l10n.howWasYourDayHint,
                      style: context.text.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.edit_outlined, color: Theme.of(context).colorScheme.onPrimary),
            ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.screen, vertical: Space.xxl),
      child: Column(
        children: [
          const Text('📔', style: TextStyle(fontSize: 48)),
          const SizedBox(height: Space.lg),
          Text(l10n.homeEmptyTitle, style: context.text.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: Space.sm),
          Text(l10n.homeEmptyBody, style: context.text.bodySmall, textAlign: TextAlign.center),
          const SizedBox(height: Space.xl),
          FilledButton(
            onPressed: () => openNewEntry(context),
            child: Text(l10n.startWriting),
          ),
        ],
      ),
    );
  }
}
