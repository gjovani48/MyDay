import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../l10n/l10n.dart';
import '../application/onboarding_providers.dart';
import 'welcome_art.dart';

/// The 4-card welcome tour: on first launch, and again from Profile when
/// [replay] is true.
class WelcomeScreen extends ConsumerStatefulWidget {
  const WelcomeScreen({super.key, this.replay = false});

  final bool replay;

  @override
  ConsumerState<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends ConsumerState<WelcomeScreen> {
  static const _count = 4;
  final _pages = PageController();
  var _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _next() {
    if (_index == _count - 1) {
      _finish();
    } else if (MediaQuery.disableAnimationsOf(context)) {
      _pages.jumpToPage(_index + 1);
    } else {
      _pages.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    }
  }

  Future<void> _finish() async {
    if (widget.replay) {
      context.pop();
      return;
    }
    final next = await finishWelcomeTour(ref);
    if (mounted) context.go(next);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cards = [
      (l10n.tour1Title, l10n.tour1Body),
      (l10n.tour2Title, l10n.tour2Body),
      (l10n.tour3Title, l10n.tour3Body),
      (l10n.tour4Title, l10n.tour4Body),
    ];
    final last = _index == _count - 1;

    return Scaffold(
      body: DotGridPaper(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.sm, 0),
                  // Hidden on the last card, where the button finishes.
                  child: Visibility.maintain(
                    visible: !last,
                    child: TextButton(onPressed: _finish, child: Text(l10n.tourSkip)),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pages,
                  itemCount: _count,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) =>
                      _Card(step: i, title: cards[i].$1, body: cards[i].$2, note: l10n.tourArtNote),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.screen + Space.sm,
                  Space.lg,
                  Space.screen + Space.sm,
                  Space.xl,
                ),
                child: Column(
                  spacing: Space.xl,
                  children: [
                    _Dots(index: _index, count: _count),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _next,
                        child: Text(last ? l10n.tourStart : l10n.tourNext),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One card: the picture, then the title and text. Scrolls when large text
/// doesn't fit; the picture shrinks first.
class _Card extends StatelessWidget {
  const _Card({required this.step, required this.title, required this.body, required this.note});

  final int step;
  final String title;
  final String body;
  final String note;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final artHeight = (constraints.maxHeight * 0.55).clamp(120.0, 330.0);
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: Space.screen + Space.sm),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                height: artHeight,
                child: WelcomeArt(step, note: note),
              ),
              const SizedBox(height: Space.xxl),
              Semantics(
                header: true,
                child: Text(title, textAlign: TextAlign.center, style: context.text.headlineSmall),
              ),
              const SizedBox(height: Space.md),
              Text(
                body,
                textAlign: TextAlign.center,
                style: context.text.bodyLarge?.copyWith(color: context.colors.mutedInk),
              ),
              const SizedBox(height: Space.lg),
            ],
          ),
        ),
      );
    },
  );
}

/// Which card is showing: a long charcoal dash, the rest dots.
class _Dots extends StatelessWidget {
  const _Dots({required this.index, required this.count});

  final int index;
  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.tourStep(index + 1, count),
    child: ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: Space.sm,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 220),
              width: i == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index ? context.colors.charcoal : context.colors.track,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    ),
  );
}
