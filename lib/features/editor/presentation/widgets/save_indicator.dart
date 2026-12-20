import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../application/editor_controller.dart';

/// "Saving…", "Saved ✓" or "Couldn't save" in the editor's top bar.
class SaveIndicator extends StatelessWidget {
  const SaveIndicator({super.key, required this.status});

  final SaveStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final (IconData? icon, String? label, Color color) = switch (status) {
      SaveStatus.idle => (null, null, colors.mutedInk),
      SaveStatus.pending || SaveStatus.saving => (null, l10n.saving, colors.mutedInk),
      SaveStatus.saved => (Icons.check_rounded, l10n.saved, colors.sage),
      SaveStatus.failed => (
        Icons.error_outline_rounded,
        l10n.saveFailed,
        Theme.of(context).colorScheme.error,
      ),
    };
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: label == null
          ? const SizedBox.shrink()
          : Semantics(
              key: ValueKey(status),
              liveRegion: true,
              label: label,
              excludeSemantics: true,
              // On its own pill so it's readable on any page background.
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.xs),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(Radii.button),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) Icon(icon, size: 18, color: color),
                    const SizedBox(width: Space.xs),
                    Text(label, style: context.text.labelSmall?.copyWith(color: color)),
                  ],
                ),
              ),
            ),
    );
  }
}
