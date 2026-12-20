import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';

/// Mood 1 (awful) to 5 (great).
const moodValues = [1, 2, 3, 4, 5];

String moodEmoji(int mood) => switch (mood) {
  1 => '😞',
  2 => '🙁',
  3 => '😐',
  4 => '🙂',
  _ => '😄',
};

String moodLabel(BuildContext context, int mood) {
  final l10n = context.l10n;
  return switch (mood) {
    1 => l10n.mood1,
    2 => l10n.mood2,
    3 => l10n.mood3,
    4 => l10n.mood4,
    _ => l10n.mood5,
  };
}

/// The small sage dot in front of a mood's name.
class MoodDot extends StatelessWidget {
  const MoodDot({super.key});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 6,
    child: DecoratedBox(
      decoration: BoxDecoration(shape: BoxShape.circle, color: context.colors.sage),
    ),
  );
}
