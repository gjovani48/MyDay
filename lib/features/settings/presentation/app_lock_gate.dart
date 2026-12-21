import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../app/widgets/sunrise.dart';
import '../../../l10n/l10n.dart';
import '../application/app_lock.dart';
import '../data/device_lock.dart';

/// Puts the lock screen, or a plain cover, over the whole app. The app stays
/// underneath, so an open page keeps its place, but it can't be seen, read
/// by a screen reader or typed into while locked.
class AppLockGate extends ConsumerWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (:locked, :covered) = ref.watch(appLockProvider);
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          excluding: locked,
          child: ExcludeFocus(
            excluding: locked,
            child: TickerMode(enabled: !locked, child: child),
          ),
        ),
        if (locked) const LockScreen() else if (covered) const _PrivacyCover(),
      ],
    );
  }
}

/// Logo, a short line, and Unlock. Asks the phone to unlock once when it
/// appears; after that, the Unlock button tries again.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  late final AppLifecycleListener _lifecycle;
  var _asked = false;
  var _busy = false;
  UnlockResult? _last;

  @override
  void initState() {
    super.initState();
    // The phone's prompt can only show while MyDay is on screen.
    _lifecycle = AppLifecycleListener(onResume: _askOnce);
    if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _askOnce());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _askOnce() {
    if (_asked || !mounted) return;
    _asked = true;
    _unlock();
  }

  Future<void> _unlock() async {
    if (_busy) return;
    setState(() => _busy = true);
    final result = await ref
        .read(appLockProvider.notifier)
        .unlock(reason: context.l10n.appLockReason);
    if (mounted) {
      setState(() {
        _busy = false;
        _last = result;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final problem = switch (_last) {
      UnlockResult.lockedOut => l10n.appLockLockedOut,
      UnlockResult.failed => l10n.appLockFailed,
      _ => null,
    };
    // Sits above the navigator, so it brings its own Material.
    return Material(
      type: MaterialType.transparency,
      child: DotGridPaper(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: Space.screen, vertical: Space.xl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: MyDayLogo(size: 80)),
                    const SizedBox(height: Space.xl),
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.appLockTitle,
                        textAlign: TextAlign.center,
                        style: context.text.headlineSmall,
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    Text(
                      l10n.appLockBody,
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge?.copyWith(color: context.colors.mutedInk),
                    ),
                    const SizedBox(height: Space.xxl),
                    FilledButton.icon(
                      onPressed: _busy ? null : _unlock,
                      icon: const Icon(Icons.lock_open_rounded),
                      label: Text(l10n.appLockUnlock),
                    ),
                    if (problem != null) ...[
                      const SizedBox(height: Space.lg),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          problem,
                          textAlign: TextAlign.center,
                          style: context.text.bodyMedium?.copyWith(color: context.colors.alert),
                        ),
                      ),
                    ],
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

/// What the app switcher shows while app lock is on: just the logo.
class _PrivacyCover extends StatelessWidget {
  const _PrivacyCover() : super(key: const ValueKey('privacyCover'));

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: DotGridPaper(child: Center(child: MyDayLogo(size: 80))),
  );
}
