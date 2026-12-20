import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../l10n/l10n.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry.dart';
import '../../entries/presentation/mood.dart';
import '../../entries/presentation/page_photo.dart';
import '../../templates/application/template_providers.dart';
import '../../templates/data/page_template.dart';
import '../../templates/presentation/template_picker_screen.dart';

const _timeWidth = 64.0;
const _threadX = _timeWidth + 4;

/// A day's pages in the order they were started, on a dashed thread. The
/// newest is open: sage, bookmarked, with a few of its words.
class Timeline extends StatelessWidget {
  const Timeline({super.key, required this.entries});

  final List<Entry> entries;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _ThreadPainter(context.colors.mutedInk.withValues(alpha: 0.4)),
    child: Column(
      children: [
        for (final (i, entry) in entries.indexed)
          Padding(
            padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
            child: _TimelineRow(entry: entry, isOpen: i == entries.length - 1),
          ),
      ],
    ),
  );
}

class _ThreadPainter extends CustomPainter {
  const _ThreadPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (var y = 24.0; y < size.height; y += 8) {
      canvas.drawLine(Offset(_threadX, y), Offset(_threadX, y + 4), paint);
    }
  }

  @override
  bool shouldRepaint(_ThreadPainter old) => old.color != color;
}

class _TimelineRow extends ConsumerWidget {
  const _TimelineRow({required this.entry, required this.isOpen});

  final Entry entry;
  final bool isOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final template = ref.watch(templateProvider(entry.templateId));
    final title = entry.title.trim().isEmpty ? template?.name ?? l10n.untitled : entry.title.trim();
    final photos = {
      for (final b in entry.blocks)
        if (b is PhotoBlock && b.hasPhoto) b.photoId,
    };
    final words = entry.bodyText.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final details = [
      if (template != null)
        template.name == title ? templateGroupLabel(l10n, template.group) : template.name,
      if (entry.mood case final mood?) moodLabel(context, mood),
      if (photos.isNotEmpty)
        l10n.photoCount(photos.length)
      else
        l10n.readMinutes((words / 200).ceil().clamp(1, 999)),
    ].join(' · ');
    final preview = entry.bodyText.replaceAll('\n', ' ').trim();

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          top: 18,
          width: _timeWidth - 6,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              DateFormat.jm(locale).format(entry.createdAt),
              style: context.text.labelSmall?.copyWith(fontSize: 13),
            ),
          ),
        ),
        Positioned(
          left: _threadX - 5,
          top: 22,
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isOpen ? colors.honey : colors.paper,
              border: Border.all(color: isOpen ? colors.honey : colors.mutedInk, width: 2),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: _timeWidth + 16),
          child: Card(
            color: isOpen ? colors.sageTint : null,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => openEntry(context, entry.id),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: isOpen ? colors.surface : colors.paper,
                            borderRadius: BorderRadius.circular(Radii.photo),
                          ),
                          child: Icon(_groupIcon(template?.group), size: 20),
                        ),
                        const SizedBox(width: Space.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: context.text.titleSmall?.copyWith(fontSize: 15, height: 1.3),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                details,
                                style: context.text.labelSmall?.copyWith(
                                  color: isOpen ? colors.sage : null,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // The ribbon hangs here on the open page.
                        if (isOpen)
                          const SizedBox(width: 28)
                        else
                          Icon(Icons.chevron_right_rounded, size: 20, color: colors.mutedInk),
                      ],
                    ),
                    if (photos.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        spacing: 6,
                        children: [
                          for (final id in photos.take(3))
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: SizedBox(width: 56, height: 42, child: PagePhoto(photoId: id)),
                            ),
                        ],
                      ),
                    ],
                    if (isOpen && preview.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 10),
                        decoration: BoxDecoration(
                          color: colors.surface.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(Radii.photo),
                        ),
                        child: Text(
                          preview,
                          style: scribbleStyle(colors.ink).copyWith(height: 1.15),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (isOpen) const Positioned(right: 18, top: -1, child: RibbonBookmark(height: 40)),
      ],
    );
  }
}

IconData _groupIcon(TemplateGroup? group) => switch (group) {
  TemplateGroup.everyday => Icons.wb_sunny_outlined,
  TemplateGroup.feelings => Icons.sentiment_satisfied_outlined,
  TemplateGroup.adventures => Icons.landscape_outlined,
  TemplateGroup.growth => Icons.trending_up_rounded,
  TemplateGroup.moments => Icons.auto_awesome_outlined,
  TemplateGroup.life => Icons.favorite_border_rounded,
  TemplateGroup.premium => Icons.auto_stories_outlined,
  null => Icons.edit_outlined,
};
