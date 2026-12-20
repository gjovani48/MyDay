import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/entry.dart';
import 'mood.dart';
import 'page_photo.dart';

/// A page in a list: date, mood, title and the first lines of text.
class EntryCard extends StatelessWidget {
  const EntryCard({super.key, required this.entry, required this.onTap, this.preview});

  final Entry entry;
  final VoidCallback onTap;

  /// Replaces the plain preview text, e.g. with search highlights.
  final Widget? preview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final date = DateFormat.MMMEd(locale).format(entry.entryDate);
    final title = entry.title.trim().isEmpty ? l10n.untitled : entry.title.trim();
    final body = entry.bodyText.replaceAll('\n', ' ');

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (entry.coverPhotoId case final cover?)
              AspectRatio(
                aspectRatio: 16 / 9,
                child: PagePhoto(photoId: cover, label: l10n.coverPhoto),
              ),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(date.toUpperCase(), style: context.text.labelSmall)),
                      if (entry.mood case final mood?)
                        Semantics(
                          label: l10n.moodSemantics(moodLabel(context, mood)),
                          excludeSemantics: true,
                          child: Text(moodEmoji(mood), style: const TextStyle(fontSize: 20)),
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    title,
                    style: context.text.titleSmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: Space.xs),
                  preview ??
                      Text(
                        body.isEmpty ? l10n.noWordsYet : body,
                        style: context.text.bodySmall?.copyWith(color: colors.mutedInk),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
