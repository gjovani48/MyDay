import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../app/widgets/sunrise.dart';
import '../../../l10n/l10n.dart';
import '../application/account_providers.dart';

/// Sign in to back up the diary. "Continue without account" is always there.
/// Apple and Facebook buttons come later.
class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  var _busy = false;

  /// Back to where the person came from, or Home after the welcome tour.
  void _leave() => context.canPop() ? context.pop() : context.go(Routes.home);

  Future<void> _google() async {
    if (_busy) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.signInFailed;
    try {
      final account = await ref.read(authServiceProvider).signInWithGoogle();
      if (account != null && mounted) _leave();
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        leading: CloseButton(onPressed: _leave),
      ),
      extendBodyBehindAppBar: true,
      body: DotGridPaper(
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
                    Text(
                      l10n.signInTitle,
                      textAlign: TextAlign.center,
                      style: context.text.headlineSmall,
                    ),
                    const SizedBox(height: Space.md),
                    Text(
                      l10n.signInBody,
                      textAlign: TextAlign.center,
                      style: context.text.bodyLarge?.copyWith(color: context.colors.mutedInk),
                    ),
                    const SizedBox(height: Space.xxl),
                    FilledButton.icon(
                      onPressed: _busy ? null : _google,
                      icon: _busy
                          ? SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: context.colors.onCharcoal,
                              ),
                            )
                          : const _GoogleMark(),
                      label: Text(l10n.signInGoogle),
                    ),
                    const SizedBox(height: Space.sm),
                    TextButton(onPressed: _busy ? null : _leave, child: Text(l10n.signInSkip)),
                    const SizedBox(height: Space.xl),
                    Text(
                      l10n.signInPhotosNote,
                      textAlign: TextAlign.center,
                      style: context.text.labelSmall,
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

/// A plain "G" in a white circle; the button's text says what it does.
class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: 22,
      height: 22,
      alignment: Alignment.center,
      decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
      child: Text(
        'G',
        style: const TextStyle(
          color: Color(0xFF4285F4),
          fontSize: 14,
          height: 1,
        ).weight(FontWeight.w800),
      ),
    ),
  );
}
