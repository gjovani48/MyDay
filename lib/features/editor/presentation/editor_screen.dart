import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/clock.dart';
import '../../../l10n/l10n.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/entry_style.dart';
import '../../entries/data/page_palette.dart';
import '../../entries/presentation/mood.dart';
import '../../entries/presentation/page_background.dart';
import '../../entries/presentation/page_cover.dart';
import '../../entries/presentation/page_text_styles.dart';
import '../application/editor_controller.dart';
import '../data/photo_picker.dart';
import 'widgets/block_widgets.dart';
import 'widgets/mood_sheet.dart';
import 'widgets/save_indicator.dart';
import 'widgets/style_sheet.dart';

/// Writing a page. Changes save automatically.
class EditorScreen extends ConsumerStatefulWidget {
  const EditorScreen({super.key, required this.args});

  final EditorArgs args;

  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  late final AppLifecycleListener _lifecycle;

  /// A block just added, to focus once it's built.
  String? _focusBlockId;

  /// The block last typed in: new photos go right after it.
  String? _lastBlockId;

  EditorController get _controller => ref.read(editorControllerProvider(widget.args).notifier);

  @override
  void initState() {
    super.initState();
    // Save straight away if the app is sent to the background or closed.
    _lifecycle = AppLifecycleListener(
      onInactive: () => _controller.save(),
      onHide: () => _controller.save(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _pickMood(int? current) async {
    final choice = await showMoodSheet(context, current: current);
    switch (choice) {
      case MoodPicked(:final mood):
        _controller.setMood(mood);
      case MoodCleared():
        _controller.setMood(null);
      case null:
        break;
    }
  }

  Future<void> _pickDate(DateTime current) async {
    final now = ref.read(clockProvider)();
    final picked = await showDatePicker(
      context: context,
      initialDate: current,
      firstDate: DateTime(1900),
      lastDate: DateTime(now.year, now.month, now.day),
    );
    if (picked != null) _controller.setDate(picked);
  }

  void _addBlock(Block block, String? afterId) {
    setState(() => _focusBlockId = block.id);
    _controller.insertBlock(block, afterId: afterId);
  }

  void _openStyle(StyleTab tab) =>
      showStyleSheet(context, args: widget.args, tab: tab, insertPhotosAfter: _lastBlockId);

  Future<void> _fillPhoto(String blockId) => runPhotoAction(context, () async {
    final path = await ref.read(photoPickerProvider).pickOne();
    if (path != null && mounted) await _controller.fillPhoto(blockId, path);
  });

  /// The story is made from the saved page, so save first.
  Future<void> _shareStory() async {
    FocusManager.instance.primaryFocus?.unfocus();
    await _controller.save();
    if (!mounted) return;
    final status = ref.read(editorControllerProvider(widget.args)).value?.status;
    if (status == SaveStatus.saved) openStory(context, widget.args.id);
  }

  Future<void> _confirmDelete() async {
    final l10n = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteEntryConfirmTitle),
        content: Text(l10n.deleteEntryConfirmBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await _controller.delete();
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(editorControllerProvider(widget.args));
    final editor = async.value;
    final style = editor?.entry.style ?? const EntryStyle();
    // A photo background can be anything, so the bar takes the veil's side.
    final barColor = style.background.kind == BackgroundKind.photo
        ? (isLightColor(style.ink) ? const Color(0xFF2B2A33) : const Color(0xFFFFFDF8))
        : Color(style.background.baseColor);

    return PopScope(
      // Finish saving (and drop the page if it was left empty) on the way out.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _controller.close();
      },
      child: Scaffold(
        backgroundColor: barColor,
        appBar: AppBar(
          backgroundColor: barColor,
          foregroundColor: Color(style.ink),
          leading: BackButton(onPressed: () => Navigator.of(context).maybePop()),
          title: editor == null ? null : SaveIndicator(status: editor.status),
          centerTitle: true,
          actions: [
            if (editor != null)
              IconButton(
                tooltip: l10n.shareStory,
                icon: const Icon(Icons.ios_share_rounded),
                // Nothing to share until something is written.
                onPressed: editor.status == SaveStatus.idle ? null : _shareStory,
              ),
            if (editor != null)
              PopupMenuButton<String>(
                tooltip: l10n.moreOptions,
                onSelected: (_) => _confirmDelete(),
                itemBuilder: (context) => [
                  PopupMenuItem(value: 'delete', child: Text(l10n.deleteEntry)),
                ],
              ),
          ],
        ),
        body: switch (async) {
          AsyncData(value: final state) => _EditorBody(
            entry: state.entry,
            focusBlockId: _focusBlockId,
            onPickMood: () => _pickMood(state.entry.mood),
            onPickDate: () => _pickDate(state.entry.entryDate),
            onAddBlock: _addBlock,
            onOpenStyle: _openStyle,
            onFillPhoto: _fillPhoto,
            onBlockFocused: (id) => _lastBlockId = id,
          ),
          AsyncError() => Center(child: Text(l10n.loadError)),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _EditorBody extends ConsumerWidget {
  const _EditorBody({
    required this.entry,
    required this.focusBlockId,
    required this.onPickMood,
    required this.onPickDate,
    required this.onAddBlock,
    required this.onOpenStyle,
    required this.onFillPhoto,
    required this.onBlockFocused,
  });

  final Entry entry;
  final String? focusBlockId;
  final VoidCallback onPickMood;
  final VoidCallback onPickDate;
  final void Function(Block block, String? afterId) onAddBlock;
  final ValueChanged<StyleTab> onOpenStyle;
  final ValueChanged<String> onFillPhoto;
  final ValueChanged<String> onBlockFocused;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final args = EditorArgs(id: entry.id);
    final controller = ref.read(editorControllerProvider(args).notifier);
    final style = entry.style;
    final styles = PageTextStyles.of(style);
    final scaler = MediaQuery.textScalerOf(context);
    final lineHeight = styles.lineHeight(scaler);
    final locale = Localizations.localeOf(context).toString();
    final isNew = entry.isEmpty && entry.blocks.length == 1;
    final blocks = entry.blocks;

    return Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(child: PageBackdrop(style: style)),
              Positioned.fill(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (entry.coverPhotoId case final cover?)
                        PageCover(photoId: cover, frame: style.coverStyle),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Space.xxl,
                          Space.sm,
                          Space.screen,
                          Space.xxxl * 2,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _DateAndMood(
                              date: DateFormat.yMMMEd(locale).format(entry.entryDate),
                              mood: entry.mood,
                              onPickDate: onPickDate,
                              onPickMood: onPickMood,
                            ),
                            const SizedBox(height: Space.lg),
                            PageTextField(
                              text: entry.title,
                              style: styles.title,
                              hint: context.l10n.editorTitleHint,
                              hintStyle: styles.title.copyWith(color: styles.hint.color),
                              autofocus: isNew,
                              maxLines: 3,
                              textInputAction: TextInputAction.next,
                              onChanged: controller.setTitle,
                            ),
                            const SizedBox(height: Space.md),
                            CustomPaint(
                              painter: style.background.texture == 'lined'
                                  ? RuledLinesPainter(
                                      textStyle: styles.body,
                                      textScaler: scaler,
                                      lineHeight: lineHeight,
                                      isLight: isLightColor(style.background.baseColor),
                                      leftInset: Space.xxl,
                                      rightInset: Space.screen,
                                    )
                                  : null,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (final (i, block) in blocks.indexed)
                                    Focus(
                                      key: ValueKey(block.id),
                                      canRequestFocus: false,
                                      skipTraversal: true,
                                      onFocusChange: (focused) {
                                        if (focused) onBlockFocused(block.id);
                                      },
                                      child: SnapToLines(
                                        lineHeight: lineHeight,
                                        child: BlockView(
                                          block: block,
                                          styles: styles,
                                          autofocus: block.id == focusBlockId,
                                          showMenu: blocks.length > 1,
                                          canMoveUp: i > 0,
                                          canMoveDown: i < blocks.length - 1,
                                          actions: BlockActions(
                                            onChanged: controller.updateBlock,
                                            onRemove: () => controller.removeBlock(block.id),
                                            onMove: (d) => controller.moveBlock(block.id, d),
                                            onPickPhoto: () => onFillPhoto(block.id),
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        _EditorToolbar(
          onPickMood: onPickMood,
          onOpenStyle: onOpenStyle,
          // New blocks go at the end of the page.
          onAddBlock: (block) => onAddBlock(block, null),
        ),
      ],
    );
  }
}

/// Date and mood chips at the top of the page.
class _DateAndMood extends StatelessWidget {
  const _DateAndMood({
    required this.date,
    required this.mood,
    required this.onPickDate,
    required this.onPickMood,
  });

  final String date;
  final int? mood;
  final VoidCallback onPickDate;
  final VoidCallback onPickMood;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        ActionChip(
          avatar: const Icon(Icons.event_outlined, size: 18),
          label: Text(date),
          tooltip: l10n.changeDate,
          onPressed: onPickDate,
        ),
        ActionChip(
          avatar: mood == null ? const Icon(Icons.mood_outlined, size: 18) : Text(moodEmoji(mood!)),
          label: Text(mood == null ? l10n.addMood : moodLabel(context, mood!)),
          onPressed: onPickMood,
        ),
      ],
    );
  }
}

/// The bar above the keyboard: font, background, cover, photos, mood, blocks.
class _EditorToolbar extends StatelessWidget {
  const _EditorToolbar({
    required this.onPickMood,
    required this.onAddBlock,
    required this.onOpenStyle,
  });

  final ValueChanged<StyleTab> onOpenStyle;

  final VoidCallback onPickMood;
  final ValueChanged<Block> onAddBlock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final (icon, label, tab) in [
                (Icons.text_fields_rounded, l10n.fontAndInk, StyleTab.font),
                (Icons.palette_outlined, l10n.tabBackground, StyleTab.background),
                (Icons.panorama_outlined, l10n.coverPhoto, StyleTab.cover),
                (Icons.add_photo_alternate_outlined, l10n.tabPhotos, StyleTab.photos),
              ])
                IconButton(tooltip: label, icon: Icon(icon), onPressed: () => onOpenStyle(tab)),
              IconButton(
                tooltip: l10n.addMood,
                icon: const Icon(Icons.mood_outlined),
                onPressed: onPickMood,
              ),
              PopupMenuButton<Block Function()>(
                tooltip: l10n.addBlock,
                icon: const Icon(Icons.add_box_outlined),
                onSelected: (make) => onAddBlock(make()),
                itemBuilder: (context) => [
                  _blockItem(Icons.notes_rounded, l10n.blockParagraph, ParagraphBlock.empty),
                  _blockItem(Icons.title_rounded, l10n.blockHeading, HeadingBlock.empty),
                  _blockItem(Icons.checklist_rounded, l10n.blockChecklist, ChecklistBlock.empty),
                  _blockItem(Icons.star_outline_rounded, l10n.blockRating, RatingBlock.empty),
                  _blockItem(Icons.horizontal_rule_rounded, l10n.blockDivider, DividerBlock.create),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  PopupMenuItem<Block Function()> _blockItem(IconData icon, String label, Block Function() make) =>
      PopupMenuItem(
        value: make,
        child: Row(
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: Space.md),
            Text(label),
          ],
        ),
      );
}
