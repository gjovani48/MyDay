import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:showcaseview/showcaseview.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/tips.dart';

/// Where the tips on each screen live. A screen registers its scope while it
/// is open (see [CoachMarkScope]).
abstract final class TipScopes {
  static const home = 'tips-home';
  static const editor = 'tips-editor';
}

/// Registers a screen's tips while it is on screen. [onDismiss] runs when a
/// tip closes, however it closes.
class CoachMarkScope {
  CoachMarkScope(this.name, {VoidCallback? onDismiss})
    : _view = ShowcaseView.register(
        scope: name,
        // The tip card has its own buttons; taps elsewhere close it too.
        disableBarrierInteraction: false,
        disableMovingAnimation: true,
        // Reduce Motion: the tip appears without growing.
        disableScaleAnimation:
            WidgetsBinding.instance.platformDispatcher.accessibilityFeatures.disableAnimations,
        onDismiss: (_) => onDismiss?.call(),
        onFinish: onDismiss,
      );

  final String name;
  final ShowcaseView _view;

  /// Spotlights the target registered with [key].
  void show(GlobalKey key) {
    if (_view.isShowcaseRunning) return;
    _view.startShowCase([key]);
  }

  bool get isShowing => _view.isShowcaseRunning;

  void dispose() => _view.unregister();
}

/// Wraps [child] so a tip can spotlight it, with a card underneath or above
/// saying [text], and "Skip tips" and "Got it".
class CoachMark extends StatelessWidget {
  const CoachMark({
    super.key,
    required GlobalKey showcaseKey,
    required this.scope,
    required this.tip,
    required this.text,
    required this.child,
    this.shape = const StadiumBorder(),
  }) : _key = showcaseKey;

  final GlobalKey _key;
  final String scope;
  final Tip tip;
  final String text;
  final Widget child;
  final ShapeBorder shape;

  @override
  Widget build(BuildContext context) {
    return Showcase.withWidget(
      key: _key,
      scope: scope,
      targetShapeBorder: shape,
      targetPadding: const EdgeInsets.all(Space.xs),
      overlayColor: const Color(0xFF1F2421),
      overlayOpacity: 0.6,
      disableMovingAnimation: true,
      // A tap on the spotlit control or the shade counts as "Got it".
      disposeOnTap: true,
      onTargetClick: () => _gotIt(context),
      onBarrierClick: () => _seen(context),
      container: _TipCard(tip: tip, text: text, scope: scope),
      child: child,
    );
  }

  void _seen(BuildContext context) =>
      ProviderScope.containerOf(context, listen: false).read(tipsActionsProvider).markSeen(tip);

  void _gotIt(BuildContext context) {
    _seen(context);
    ShowcaseView.getNamed(scope).dismiss();
  }
}

class _TipCard extends ConsumerWidget {
  const _TipCard({required this.tip, required this.text, required this.scope});

  final Tip tip;
  final String text;
  final String scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final width = (MediaQuery.sizeOf(context).width - 2 * Space.screen).clamp(0.0, 340.0);
    Future<void> close(Future<void> Function(Tips tips) save) async {
      ShowcaseView.getNamed(scope).dismiss();
      await save(ref.read(tipsActionsProvider));
    }

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.sm, Space.sm),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          boxShadow: const [
            BoxShadow(color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 8)),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: Space.sm),
              child: Text(text, style: context.text.bodyLarge),
            ),
            const SizedBox(height: Space.sm),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: Space.xs,
              children: [
                TextButton(
                  onPressed: () => close((tips) => tips.skipAll()),
                  child: Text(l10n.tipSkip),
                ),
                FilledButton(
                  onPressed: () => close((tips) => tips.markSeen(tip)),
                  child: Text(l10n.tipGotIt),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
