import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_shell.dart';
import '../../../app/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../core/utils/clock.dart';
import '../../../l10n/l10n.dart';
import '../application/template_providers.dart';
import '../data/page_template.dart';
import 'page_preview.dart';

String templateGroupLabel(AppLocalizations l10n, TemplateGroup group) => switch (group) {
  TemplateGroup.everyday => l10n.groupEveryday,
  TemplateGroup.feelings => l10n.groupFeelings,
  TemplateGroup.adventures => l10n.groupAdventures,
  TemplateGroup.growth => l10n.groupGrowth,
  TemplateGroup.moments => l10n.groupMoments,
  TemplateGroup.life => l10n.groupLife,
  TemplateGroup.premium => l10n.groupPremium,
};

String _tagLabel(AppLocalizations l10n, TemplateTag tag) => switch (tag) {
  TemplateTag.storyReady => l10n.tagStoryReady,
  TemplateTag.minimal => l10n.tagMinimal,
  TemplateTag.moody => l10n.tagMoody,
  TemplateTag.playful => l10n.tagPlayful,
};

/// Where every new page starts: a blank page, or one of the templates.
class TemplatePickerScreen extends ConsumerStatefulWidget {
  const TemplatePickerScreen({super.key, this.date});

  /// The day the new page is for, when opened by New page. Null on the
  /// Templates tab, where a new page is for today.
  final DateTime? date;

  @override
  ConsumerState<TemplatePickerScreen> createState() => _TemplatePickerScreenState();
}

class _TemplatePickerScreenState extends ConsumerState<TemplatePickerScreen> {
  /// Recently used tiles are smaller than the grid's, in the same shape.
  static const _recentTileWidth = 128.0;
  static const _recentPreviewHeight = 114.0;

  /// Null shows every group.
  TemplateGroup? _group;

  /// Narrows down the premium templates; null shows them all.
  TemplateTag? _tag;

  Future<void> _preview(PageTemplate template) async {
    final use = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      // Over the nav bar, not behind it.
      useRootNavigator: true,
      builder: (_) => _PreviewSheet(template: template, date: _date),
    );
    if (use == true && mounted) _start(template.id);
  }

  /// The day a new page would be for.
  DateTime get _date => widget.date ?? ref.read(clockProvider)();

  void _start([String? templateId]) => switch (widget.date) {
    // The tab stays where it is, so Back returns to it.
    null => openPage(context, date: ref.read(clockProvider)(), templateId: templateId),
    final date => startPage(context, date: date, templateId: templateId),
  };

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(templatesProvider);
    final templates = [
      for (final t in async.value ?? const <PageTemplate>[])
        if ((_group == null || t.group == _group) && (_tag == null || t.tags.contains(_tag))) t,
    ];
    // Taller tiles when the phone's text is larger, so names still fit.
    final scaler = MediaQuery.textScalerOf(context);
    final labelHeight = scaler.scale(20) + scaler.scale(16) + Space.sm;
    final colors = context.colors;
    final isTab = widget.date == null;
    final total = async.value?.length ?? 0;
    final isPremium = _group == TemplateGroup.premium;
    // Only on the All view, so a chosen group shows just that group.
    final recent = _group == null
        ? ref.watch(recentTemplatesProvider).value ?? const <PageTemplate>[]
        : const <PageTemplate>[];

    return Scaffold(
      body: DotGridPaper(
        child: SafeArea(
          bottom: false,
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, 0),
                  child: Row(
                    spacing: Space.md,
                    children: [
                      if (!isTab)
                        CircleButton(
                          icon: Icons.close_rounded,
                          tooltip: l10n.close,
                          onPressed: () => Navigator.of(context).maybePop(),
                        ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.templatePickerTitle, style: context.text.headlineSmall),
                            Text(l10n.templatePickerHint, style: context.text.bodySmall),
                          ],
                        ),
                      ),
                      if (total > 0) MarginNote(l10n.templateNote(total)),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(
                    Space.screen,
                    Space.lg,
                    Space.screen,
                    Space.md,
                  ),
                  child: Row(
                    spacing: Space.sm,
                    children: [
                      for (final group in [
                        null,
                        TemplateGroup.premium,
                        ...TemplateGroup.values.where((g) => g != TemplateGroup.premium),
                      ])
                        ChoiceChip(
                          label: Text(
                            group == null ? l10n.groupAll : templateGroupLabel(l10n, group),
                          ),
                          labelStyle: context.text.labelMedium?.copyWith(
                            color: _group == group ? colors.onCharcoal : colors.ink,
                          ),
                          selectedColor: colors.charcoal,
                          showCheckmark: false,
                          selected: _group == group,
                          onSelected: (_) => setState(() {
                            _group = group;
                            _tag = null;
                          }),
                        ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: Space.screen),
                sliver: SliverList.list(
                  children: [
                    _BlankPageRow(onTap: _start),
                    if (recent.isNotEmpty) ...[
                      const SizedBox(height: 18),
                      Text(l10n.recentlyUsedTemplates, style: context.text.titleMedium),
                      const SizedBox(height: Space.md),
                      SizedBox(
                        height: _recentPreviewHeight + labelHeight,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          // Up to the screen's edges, past the side margin.
                          clipBehavior: Clip.none,
                          itemCount: recent.length,
                          separatorBuilder: (_, _) => const SizedBox(width: Space.md),
                          itemBuilder: (context, i) => SizedBox(
                            width: _recentTileWidth,
                            child: _TemplateTile(
                              key: ValueKey('recent-${recent[i].id}'),
                              template: recent[i],
                              date: _date,
                              onTap: () => _preview(recent[i]),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Text(
                      _group == null ? l10n.allTemplates : templateGroupLabel(l10n, _group!),
                      style: context.text.titleMedium,
                    ),
                    if (isPremium) ...[
                      Text(l10n.premiumHint, style: context.text.bodySmall),
                      const SizedBox(height: Space.sm),
                      Wrap(
                        spacing: Space.sm,
                        children: [
                          for (final tag in TemplateTag.values)
                            FilterChip(
                              label: Text(_tagLabel(l10n, tag)),
                              selected: _tag == tag,
                              onSelected: (on) => setState(() => _tag = on ? tag : null),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: Space.md),
                    if (async.hasError) Text(l10n.loadError),
                  ],
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  Space.screen,
                  0,
                  Space.screen,
                  isTab ? navBarInset(context) : Space.xxxl,
                ),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 260,
                    crossAxisSpacing: Space.md,
                    mainAxisSpacing: Space.lg,
                    // Premium pages are worth a longer look.
                    mainAxisExtent: (isPremium ? 226 : 150) + labelHeight,
                  ),
                  itemCount: templates.length,
                  itemBuilder: (context, i) => _TemplateTile(
                    key: ValueKey(templates[i].id),
                    template: templates[i],
                    date: _date,
                    onTap: () => _preview(templates[i]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Always first: start with nothing on the page.
class _BlankPageRow extends StatelessWidget {
  const _BlankPageRow({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      label: l10n.blankPage,
      hint: l10n.blankPageHint,
      excludeSemantics: true,
      onTap: onTap,
      child: CustomPaint(
        foregroundPainter: _DashedBorderPainter(colors.mutedInk),
        child: Material(
          color: colors.surface,
          borderRadius: BorderRadius.circular(Radii.card),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Row(
                children: [
                  const NewPageIcon(size: 46),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.blankPage, style: context.text.titleSmall),
                        Text(l10n.blankPageHint, style: context.text.bodySmall),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, size: 20, color: colors.mutedInk),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(Radii.card)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    for (final edge in outline.computeMetrics()) {
      for (var at = 0.0; at < edge.length; at += 9) {
        canvas.drawPath(edge.extractPath(at, at + 5), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}

/// The top of the template's page, with a folded corner.
class _TemplateTile extends StatelessWidget {
  const _TemplateTile({super.key, required this.template, required this.date, required this.onTap});

  final PageTemplate template;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: template.name,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: DogEar(
                foldColor: colors.track,
                borderColor: colors.line,
                child: PagePreview(
                  style: template.style,
                  title: template.titleFor(date),
                  blocks: template.createBlocks(date),
                ),
              ),
            ),
            const SizedBox(height: Space.sm),
            Text(
              template.name,
              style: context.text.labelMedium?.weight(FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              templateGroupLabel(context.l10n, template.group),
              style: context.text.labelSmall,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({required this.template, required this.date});

  final PageTemplate template;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(template.name, style: context.text.headlineSmall, textAlign: TextAlign.center),
              Text(
                templateGroupLabel(l10n, template.group),
                style: context.text.bodySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: Space.lg),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.card),
                  child: PagePreview(
                    style: template.style,
                    title: template.titleFor(date),
                    blocks: template.createBlocks(date),
                  ),
                ),
              ),
              const SizedBox(height: Space.lg),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.useThisTemplate),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
