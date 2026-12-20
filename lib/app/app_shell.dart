import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/l10n.dart';
import 'routes.dart';
import 'theme/tokens.dart';

/// The tab bar: Home, Calendar, the New entry button, Search, Settings.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    void goTab(int index) => shell.goBranch(index, initialLocation: index == shell.currentIndex);

    return Scaffold(
      body: shell,
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border(top: BorderSide(color: colors.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 72,
            child: Row(
              children: [
                _TabButton(
                  icon: Icons.home_outlined,
                  selectedIcon: Icons.home_rounded,
                  label: l10n.tabHome,
                  selected: shell.currentIndex == 0,
                  onTap: () => goTab(0),
                ),
                _TabButton(
                  icon: Icons.calendar_month_outlined,
                  selectedIcon: Icons.calendar_month_rounded,
                  label: l10n.tabCalendar,
                  selected: shell.currentIndex == 1,
                  onTap: () => goTab(1),
                ),
                Expanded(
                  child: Center(child: _NewEntryButton(label: l10n.newEntry)),
                ),
                _TabButton(
                  icon: Icons.search_outlined,
                  selectedIcon: Icons.search_rounded,
                  label: l10n.tabSearch,
                  selected: shell.currentIndex == 2,
                  onTap: () => goTab(2),
                ),
                _TabButton(
                  icon: Icons.settings_outlined,
                  selectedIcon: Icons.settings_rounded,
                  label: l10n.tabSettings,
                  selected: shell.currentIndex == 3,
                  onTap: () => goTab(3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabButton extends StatelessWidget {
  const _TabButton({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final color = selected ? colors.coral : colors.mutedInk;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: InkResponse(
          onTap: onTap,
          radius: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? selectedIcon : icon, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                style: context.text.labelSmall?.copyWith(color: color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 64 px coral circle in the middle of the tab bar.
class _NewEntryButton extends StatelessWidget {
  const _NewEntryButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Tooltip(
      message: label,
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: Material(
          color: colors.coral,
          shape: const CircleBorder(),
          elevation: 2,
          shadowColor: colors.coral.withValues(alpha: 0.4),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => openNewEntry(context),
            child: SizedBox(
              width: 64,
              height: 64,
              child: Icon(
                Icons.add_rounded,
                size: 32,
                color: Theme.of(context).colorScheme.onPrimary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
