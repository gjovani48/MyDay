import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/settings_providers.dart';

/// Settings. Profile and backup, default page style, app lock and the
/// tutorial replay are added in later milestones.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final mode = ref.watch(themeModeProvider).value ?? ThemeMode.system;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.screen, Space.xxl),
          children: [
            Text(l10n.tabSettings, style: context.text.displaySmall),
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
            ),
            const SizedBox(height: Space.xl),
            Card(
              child: ListTile(
                minTileHeight: kTouchTarget,
                leading: const Icon(Icons.info_outline_rounded),
                title: Text(l10n.settingsAbout),
                onTap: () => showAboutDialog(
                  context: context,
                  applicationName: l10n.appTitle,
                  children: [Text(l10n.aboutBody)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
