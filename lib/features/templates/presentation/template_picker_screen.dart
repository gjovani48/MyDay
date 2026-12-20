import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry_style.dart';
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
};

/// Where every new page starts: a blank page, or one of the templates.
class TemplatePickerScreen extends ConsumerStatefulWidget {
  const TemplatePickerScreen({super.key, required this.date});

  /// The day the new page is for.
  final DateTime date;

  @override
  ConsumerState<TemplatePickerScreen> createState() => _TemplatePickerScreenState();
}

class _TemplatePickerScreenState extends ConsumerState<TemplatePickerScreen> {
  /// Null shows every group.
  TemplateGroup? _group;

  Future<void> _preview(PageTemplate template) async {
    final use = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PreviewSheet(template: template),
    );
    if (use == true && mounted) {
      startPage(context, date: widget.date, templateId: template.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(templatesProvider);
    final templates = [
      for (final t in async.value ?? const <PageTemplate>[])
        if (_group == null || t.group == _group) t,
    ];
    // Taller tiles when the phone's text is larger, so names still fit.
    final nameHeight = MediaQuery.textScalerOf(context).scale(20) * 2 + Space.sm;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.templatePickerTitle)),
      body: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Space.screen),
            child: Row(
              children: [
                for (final group in [null, ...TemplateGroup.values])
                  Padding(
                    padding: const EdgeInsets.only(right: Space.sm),
                    child: ChoiceChip(
                      label: Text(group == null ? l10n.groupAll : templateGroupLabel(l10n, group)),
                      showCheckmark: false,
                      selected: _group == group,
                      onSelected: (_) => setState(() => _group = group),
                    ),
                  ),
              ],
            ),
          ),
          if (async.hasError)
            Padding(padding: const EdgeInsets.all(Space.screen), child: Text(l10n.loadError)),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final tileWidth = (box.maxWidth - Space.screen * 2 - Space.lg) / 2;
                return GridView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    Space.screen,
                    Space.md,
                    Space.screen,
                    Space.xxl,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: Space.lg,
                    mainAxisSpacing: Space.md,
                    mainAxisExtent: tileWidth * 1.25 + nameHeight,
                  ),
                  itemCount: templates.length + 1,
                  itemBuilder: (context, i) {
                    if (i == 0) {
                      return _TemplateTile(
                        name: l10n.blankPage,
                        style: const EntryStyle(),
                        blocks: const [],
                        icon: Icons.add_rounded,
                        onTap: () => startPage(context, date: widget.date),
                      );
                    }
                    final template = templates[i - 1];
                    return _TemplateTile(
                      key: ValueKey(template.id),
                      name: template.name,
                      style: template.style,
                      blocks: template.createBlocks(),
                      onTap: () => _preview(template),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplateTile extends StatelessWidget {
  const _TemplateTile({
    super.key,
    required this.name,
    required this.style,
    required this.blocks,
    required this.onTap,
    this.icon,
  });

  final String name;
  final EntryStyle style;
  final List<Block> blocks;
  final IconData? icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Radii.card),
                  border: Border.all(color: colors.line),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.card),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      PagePreview(style: style, blocks: blocks),
                      if (icon != null) Icon(icon, size: 40, color: MyDayColors.light.coral),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.sm),
            SizedBox(
              height: MediaQuery.textScalerOf(context).scale(20) * 2,
              child: Text(
                name,
                style: context.text.labelMedium,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewSheet extends StatelessWidget {
  const _PreviewSheet({required this.template});

  final PageTemplate template;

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
                  child: PagePreview(style: template.style, blocks: template.createBlocks()),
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
