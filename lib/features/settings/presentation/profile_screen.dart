import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_shell.dart';
import '../../../app/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../app/widgets/sunrise.dart';
import '../../../l10n/l10n.dart';
import '../../account/presentation/account_card.dart';
import '../../backup/presentation/backup_card.dart';
import '../../entries/application/default_style.dart';
import '../../onboarding/application/tips.dart';
import '../application/settings_providers.dart';
import '../../../core/firebase/firebase_ready.dart';
import 'app_lock_tile.dart';
import 'crash_reports_tile.dart';

/// Profile and settings: name, theme, app lock, account and cloud backup,
/// the backup file and the tutorial replay. The default page style comes
/// later.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;

    return Scaffold(
      body: DotGridPaper(
        child: SafeArea(
          bottom: false,
          child: ListView(
            padding: EdgeInsets.fromLTRB(
              Space.screen,
              Space.sm,
              Space.screen,
              navBarInset(context),
            ),
            children: [
              Text(l10n.tabProfile, style: context.text.headlineSmall),
              const SizedBox(height: Space.xl),
              Text(l10n.yourName, style: context.text.titleMedium),
              const SizedBox(height: Space.md),
              const _NameField(),
              const SizedBox(height: Space.sm),
              Text(l10n.yourNameHelp, style: context.text.labelSmall),
              const SizedBox(height: Space.xl),
              Text(l10n.settingsAppearance, style: context.text.titleMedium),
              const SizedBox(height: Space.md),
              SegmentedButton<ThemeMode>(
                segments: [
                  ButtonSegment(value: ThemeMode.system, label: Text(l10n.themeSystem)),
                  ButtonSegment(value: ThemeMode.light, label: Text(l10n.themeLight)),
                  ButtonSegment(value: ThemeMode.dark, label: Text(l10n.themeDark)),
                ],
                selected: {mode},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setThemeMode(ref, s.first),
                style: SegmentedButton.styleFrom(
                  minimumSize: const Size(0, kTouchTarget),
                  backgroundColor: context.colors.surface,
                  selectedBackgroundColor: context.colors.charcoal,
                  selectedForegroundColor: context.colors.onCharcoal,
                  side: BorderSide(color: context.colors.line),
                  textStyle: context.text.labelMedium,
                ),
              ),
              // Only once a default style was saved from a page.
              if (ref.watch(savedDefaultStyleProvider).value != null) ...[
                const SizedBox(height: Space.md),
                Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    minTileHeight: 64,
                    leading: const Icon(Icons.format_paint_outlined),
                    title: Text(l10n.defaultStyleSetting),
                    subtitle: Text(l10n.defaultStyleSettingHelp),
                    trailing: TextButton(
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        await resetDefaultStyle(ref.read(settingsRepositoryProvider));
                        messenger.showSnackBar(SnackBar(content: Text(l10n.defaultStyleWasReset)));
                      },
                      child: Text(l10n.defaultStyleReset),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: Space.xl),
              Text(l10n.settingsPrivacy, style: context.text.titleMedium),
              const SizedBox(height: Space.md),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    const AppLockTile(),
                    // Reports need Firebase; without it there's nothing to send.
                    if (ref.watch(firebaseReadyProvider)) ...[
                      Divider(height: 1, color: context.colors.line),
                      const CrashReportsTile(),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: Space.xl),
              Text(l10n.settingsAccount, style: context.text.titleMedium),
              const SizedBox(height: Space.md),
              const AccountCard(),
              const SizedBox(height: Space.xl),
              Text(l10n.settingsBackup, style: context.text.titleMedium),
              const SizedBox(height: Space.md),
              const BackupCard(),
              const SizedBox(height: Space.xl),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    ListTile(
                      minTileHeight: 56,
                      leading: const Icon(Icons.auto_stories_outlined),
                      title: Text(l10n.profileReplayTour),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        // The tips play again too, as the tour finishes.
                        ref.read(tipsActionsProvider).reset();
                        context.push('${Routes.welcome}?replay=1');
                      },
                    ),
                    Divider(height: 1, color: context.colors.line),
                    ListTile(
                      minTileHeight: 56,
                      leading: const Icon(Icons.info_outline_rounded),
                      title: Text(l10n.settingsAbout),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: l10n.appTitle,
                        applicationIcon: const MyDayLogo(size: 48),
                        children: [Text(l10n.aboutBody)],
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

/// Saves as the user types, like everything else.
class _NameField extends ConsumerStatefulWidget {
  const _NameField();

  @override
  ConsumerState<_NameField> createState() => _NameFieldState();
}

class _NameFieldState extends ConsumerState<_NameField> {
  final _controller = TextEditingController();
  var _edited = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final saved = ref.watch(displayNameProvider).value;
    // Fill in the saved name once, then leave the user's typing alone.
    if (!_edited && saved != null && _controller.text != saved) _controller.text = saved;
    return TextField(
      controller: _controller,
      maxLength: 30,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(hintText: context.l10n.yourNameHint, counterText: ''),
      onChanged: (name) {
        _edited = true;
        setDisplayName(ref, name);
      },
    );
  }
}
