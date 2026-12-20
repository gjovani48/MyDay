import 'package:flutter/semantics.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/widgets/sunrise.dart';
import '../../../core/utils/dates.dart';
import '../../../l10n/l10n.dart';

/// Seven days in a row. Swipe for the week before or after.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.week,
    required this.today,
    required this.selected,
    required this.written,
    required this.onSelect,
    required this.onMoveWeek,
  });

  final List<DateTime> week;
  final DateTime today;
  final DateTime selected;

  /// Day keys with a page.
  final Set<String> written;
  final ValueChanged<DateTime> onSelect;

  /// Called with -1 or 1.
  final ValueChanged<int> onMoveWeek;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      // Swiping is hard with a screen reader, so offer it as actions too.
      customSemanticsActions: {
        CustomSemanticsAction(label: l10n.previousWeek): () => onMoveWeek(-1),
        CustomSemanticsAction(label: l10n.nextWeek): () => onMoveWeek(1),
      },
      child: GestureDetector(
        onHorizontalDragEnd: (drag) {
          final speed = drag.primaryVelocity ?? 0;
          if (speed.abs() > 100) onMoveWeek(speed > 0 ? -1 : 1);
        },
        child: Padding(
          // Room above for the sun over the selected day.
          padding: const EdgeInsets.fromLTRB(14, 11, 14, 0),
          child: Row(
            children: [
              for (final day in week)
                Expanded(
                  child: _Day(
                    day: day,
                    isToday: isSameDay(day, today),
                    isSelected: isSameDay(day, selected),
                    hasPage: written.contains(toDayKey(day)),
                    onTap: () => onSelect(day),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Day extends StatelessWidget {
  const _Day({
    required this.day,
    required this.isToday,
    required this.isSelected,
    required this.hasPage,
    required this.onTap,
  });

  final DateTime day;
  final bool isToday;
  final bool isSelected;
  final bool hasPage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final label = [
      DateFormat.MMMMEEEEd(locale).format(day),
      if (isToday) l10n.today,
      if (hasPage) l10n.dayHasPage,
    ].join(', ');

    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          if (isSelected) const Positioned(top: -10, child: HalfSun()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: Material(
              color: isSelected ? colors.charcoal : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 72),
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: Space.sm),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: [
                        Text(
                          DateFormat.E(locale).format(day),
                          style: context.text.labelSmall?.copyWith(
                            color: isSelected ? colors.onCharcoal : null,
                          ),
                        ),
                        Text(
                          '${day.day}',
                          style: context.text.titleSmall?.copyWith(
                            fontSize: 17,
                            color: isSelected ? colors.onCharcoal : null,
                            // Today stands out even when another day is chosen.
                            decoration: isToday && !isSelected ? TextDecoration.underline : null,
                            decorationColor: colors.honey,
                            decorationThickness: 3,
                          ),
                        ),
                        const SizedBox(height: Space.xs),
                        Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: !hasPage
                                ? null
                                : isSelected
                                ? colors.honey
                                : colors.sage,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
