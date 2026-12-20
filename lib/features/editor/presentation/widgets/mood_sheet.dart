import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../entries/presentation/mood.dart';

/// Result of [showMoodSheet]: a mood, or cleared.
sealed class MoodChoice {}

final class MoodPicked extends MoodChoice {
  MoodPicked(this.mood);
  final int mood;
}

final class MoodCleared extends MoodChoice {}

/// Asks "How did today feel?" with five faces. Returns null if dismissed.
Future<MoodChoice?> showMoodSheet(BuildContext context, {int? current}) {
  return showModalBottomSheet<MoodChoice>(
    context: context,
    builder: (context) {
      final colors = context.colors;
      final l10n = context.l10n;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.moodPickerTitle, style: context.text.titleMedium),
              const SizedBox(height: Space.xl),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  for (final mood in moodValues)
                    Semantics(
                      button: true,
                      selected: mood == current,
                      label: moodLabel(context, mood),
                      excludeSemantics: true,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(Radii.card),
                        onTap: () => Navigator.pop(context, MoodPicked(mood)),
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 56, minHeight: 72),
                          padding: const EdgeInsets.all(Space.sm),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(Radii.card),
                            color: mood == current ? colors.coral.withValues(alpha: 0.15) : null,
                            border: Border.all(
                              color: mood == current ? colors.coral : Colors.transparent,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(moodEmoji(mood), style: const TextStyle(fontSize: 32)),
                              const SizedBox(height: Space.xs),
                              Text(moodLabel(context, mood), style: context.text.labelSmall),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              if (current != null) ...[
                const SizedBox(height: Space.lg),
                TextButton(
                  onPressed: () => Navigator.pop(context, MoodCleared()),
                  child: Text(l10n.clearMood),
                ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
