import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/onboarding/application/tips.dart';
import '../features/onboarding/presentation/coach_mark.dart';
import '../l10n/l10n.dart';
import 'routes.dart';
import 'theme/app_theme.dart';
import 'theme/tokens.dart';
import 'widgets/journal_paper.dart';

/// The floating nav bar: Home, Journal, Templates, Profile, and the New page
/// button at its right end.
class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell> {
  final _newPageTip = GlobalKey();
  /// Registered first thing, before the tips' targets are built.
  late final CoachMarkScope _tips;
  Timer? _tipTimer;

  @override
  void initState() {
    super.initState();
    _tips = CoachMarkScope(TipScopes.home);
    ref.listenManual(homeTipReadyProvider, (_, ready) {
      if (ready) _scheduleTip();
    }, fireImmediately: true);
  }

  @override
  void didUpdateWidget(AppShell old) {
    super.didUpdateWidget(old);
    if (widget.shell.currentIndex == 0 && old.shell.currentIndex != 0) _scheduleTip();
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _tips.dispose();
    super.dispose();
  }

  /// Points at New page once Home has settled, if nothing covers it.
  void _scheduleTip() {
    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 700), () {
      final onTop = ModalRoute.of(context)?.isCurrent ?? true;
      if (mounted && onTop && widget.shell.currentIndex == 0 && ref.read(homeTipReadyProvider)) {
        _tips.show(_newPageTip);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    final l10n = context.l10n;
    final colors = context.colors;
    final tabs = [
      (Icons.home_outlined, l10n.tabHome),
      (Icons.calendar_today_outlined, l10n.tabJournal),
      (Icons.auto_stories_outlined, l10n.tabTemplates),
      (Icons.person_outline_rounded, l10n.tabProfile),
    ];

    return Scaffold(
      // Screens scroll behind the floating bar. They leave room for it with
      // [navBarInset].
      extendBody: true,
      body: shell,
      bottomNavigationBar: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: Space.md),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: colors.line),
              boxShadow: const [
                BoxShadow(color: Color(0x1A1F2421), blurRadius: 30, offset: Offset(0, 10)),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, Space.sm, Space.sm, Space.sm),
              child: LayoutBuilder(
                builder: (context, box) => Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (final (i, (icon, label)) in tabs.indexed)
                      _TabButton(
                        icon: icon,
                        label: label,
                        selected: shell.currentIndex == i,
                        // Very narrow phones only have room for the icons.
                        showLabel: box.maxWidth >= 322,
                        onTap: () => shell.goBranch(i, initialLocation: i == shell.currentIndex),
                      ),
                    CoachMark(
                      showcaseKey: _newPageTip,
                      scope: TipScopes.home,
                      tip: Tip.newPage,
                      text: l10n.tipNewPage,
                      shape: const CircleBorder(),
                      child: _NewPageButton(label: l10n.newEntry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Space to leave at the bottom of a tab so its last item clears the nav bar.
double navBarInset(BuildContext context) => MediaQuery.paddingOf(context).bottom + Space.xl;

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final withLabel = selected && showLabel;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: selected ? colors.sageTint : Colors.transparent,
        shape: const StadiumBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            height: kTouchTarget,
            constraints: const BoxConstraints(minWidth: kTouchTarget),
            padding: EdgeInsets.symmetric(horizontal: withLabel ? 14 : 0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 22, color: selected ? colors.sage : colors.mutedInk),
                if (withLabel) ...[
                  const SizedBox(width: 6),
                  Text(
                    label,
                    // The bar can't grow, so its text only grows a little.
                    textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2),
                    style: context.text.labelSmall
                        ?.copyWith(fontSize: 11, color: colors.sage)
                        .weight(FontWeight.w700),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NewPageButton extends StatelessWidget {
  const _NewPageButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: label,
    excludeFromSemantics: true,
    child: Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      onTap: () => openNewEntry(context),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => openNewEntry(context),
        child: const NewPageIcon(),
      ),
    ),
  );
}
