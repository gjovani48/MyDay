import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/dates.dart';
import '../../../l10n/l10n.dart';
import '../../entries/application/entries_providers.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/page_palette.dart';
import '../../entries/presentation/mood.dart';
import '../../entries/presentation/page_background.dart';
import '../../entries/presentation/page_cover.dart';
import '../../entries/presentation/page_design_art.dart';
import '../../entries/presentation/page_text_styles.dart';
import '../../onboarding/application/tips.dart';
import '../../onboarding/presentation/coach_mark.dart';
import '../../templates/application/template_providers.dart';
import '../application/editor_controller.dart';
import 'photo_actions.dart';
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

  // Coach marks for the first page: Aa, then Saved after a save, then share.
  /// Registered first thing, before the tips' targets are built.
  late final CoachMarkScope _tips;
  final _fontTip = GlobalKey();
  final _savedTip = GlobalKey();
  final _shareTip = GlobalKey();
  Timer? _tipTimer;

  /// A save happened while the page was open, so the Saved tick means
  /// something.
  var _sawSave = false;

  @override
  void initState() {
    super.initState();
    _tips = CoachMarkScope(TipScopes.editor);
    if (ref.read(coachMarksEnabledProvider)) {
      ref.listenManual(tipsProvider, (_, _) => _scheduleTip(), fireImmediately: true);
      ref.listenManual(editorControllerProvider(widget.args), (_, next) {
        final status = next.value?.status;
        if (status == SaveStatus.pending || status == SaveStatus.saving) _sawSave = true;
        // Typing again puts off any tip; it comes once the page is saved.
        _scheduleTip();
      });
    }
    // Save straight away if the app is sent to the background or closed.
    _lifecycle = AppLifecycleListener(
      onInactive: () => _controller.save(),
      onHide: () => _controller.save(),
    );
  }

  @override
  void dispose() {
    _tipTimer?.cancel();
    _tips.dispose();
    _lifecycle.dispose();
    super.dispose();
  }

  void _scheduleTip() {
    _tipTimer?.cancel();
    _tipTimer = Timer(const Duration(milliseconds: 900), _showNextTip);
  }

  /// Shows the first tip that is due and fits the moment, one at a time, and
  /// never over a sheet or while saving.
  void _showNextTip() {
    final tips = ref.read(tipsProvider).value;
    final editor = ref.read(editorControllerProvider(widget.args)).value;
    final onTop = ModalRoute.of(context)?.isCurrent ?? false;
    if (!mounted || !onTop || tips == null || editor == null || _tips.isShowing) return;
    final saved = editor.status == SaveStatus.saved;
    final key = switch (tips) {
      _ when tips.shouldShow(Tip.font) => _fontTip,
      _ when tips.shouldShow(Tip.saved) && saved && _sawSave => _savedTip,
      _ when tips.shouldShow(Tip.share) && saved && !tips.shouldShow(Tip.saved) => _shareTip,
      _ => null,
    };
    if (key != null) _tips.show(key);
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

  Future<void> _fillPhoto(String blockId) => pickPhotoInto(context, ref, widget.args, blockId);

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
    // The message is shown on the screen below, after this one closes.
    final messenger = ScaffoldMessenger.of(context);
    final repository = ref.read(entryRepositoryProvider);
    // With VoiceOver or TalkBack on it stays until closed, so there's time to
    // reach Undo; otherwise it goes after 6 s.
    final screenReader = MediaQuery.accessibleNavigationOf(context);
    final id = widget.args.id;
    await _controller.delete();
    if (!mounted) return;
    Navigator.of(context).pop();
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.pageDeleted),
          duration: const Duration(seconds: 6),
          persist: screenReader,
          showCloseIcon: screenReader,
          action: SnackBarAction(label: l10n.undo, onPressed: () => repository.restoreEntry(id)),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final async = ref.watch(editorControllerProvider(widget.args));
    final editor = async.value;
    return PopScope(
      // Finish saving (and drop the page if it was left empty) on the way out.
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _controller.close();
      },
      child: Scaffold(
        body: DotGridPaper(
          child: SafeArea(
            child: Column(
              children: [
                _Header(
                  editor: editor,
                  savedTip: _savedTip,
                  shareTip: _shareTip,
                  onPickDate: _pickDate,
                  onShare: _shareStory,
                  onDelete: _confirmDelete,
                ),
                Expanded(
                  child: switch (async) {
                    AsyncData(value: final state) => _EditorBody(
                      entry: state.entry,
                      focusBlockId: _focusBlockId,
                      onPickMood: () => _pickMood(state.entry.mood),
                      onAddBlock: _addBlock,
                      onOpenStyle: _openStyle,
                      onFillPhoto: _fillPhoto,
                      onBlockFocused: (id) => _lastBlockId = id,
                      fontTip: _fontTip,
                    ),
                    AsyncError() => Center(child: Text(l10n.loadError)),
                    _ => const Center(child: CircularProgressIndicator()),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Back, the date with the save state under it, share and more.
class _Header extends StatelessWidget {
  const _Header({
    required this.editor,
    required this.savedTip,
    required this.shareTip,
    required this.onPickDate,
    required this.onShare,
    required this.onDelete,
  });

  final EditorState? editor;
  final GlobalKey savedTip;
  final GlobalKey shareTip;
  final ValueChanged<DateTime> onPickDate;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = Localizations.localeOf(context).toString();
    final editor = this.editor;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.xs),
      child: Row(
        children: [
          CircleButton(
            icon: Icons.chevron_left_rounded,
            tooltip: l10n.back,
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: editor == null
                ? const SizedBox.shrink()
                // The date and Saved under it are one 48 px button, so it's
                // easy to hit.
                : Center(
                    child: Semantics(
                      button: true,
                      hint: l10n.changeDate,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(Radii.button),
                        onTap: () => onPickDate(editor.entry.entryDate),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: kTouchTarget),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(Space.md, Space.xs, Space.md, 2),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  DateFormat.MMMEd(locale).format(editor.entry.entryDate),
                                  style: context.text.titleSmall,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                CoachMark(
                                  showcaseKey: savedTip,
                                  scope: TipScopes.editor,
                                  tip: Tip.saved,
                                  text: l10n.tipSaved,
                                  child: SaveIndicator(status: editor.status),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
          if (editor != null) ...[
            CoachMark(
              showcaseKey: shareTip,
              scope: TipScopes.editor,
              tip: Tip.share,
              text: l10n.tipShare,
              shape: const CircleBorder(),
              child: CircleButton(
                icon: Icons.ios_share_rounded,
                tooltip: l10n.shareStory,
                // Nothing to share until something is written.
                onPressed: editor.status == SaveStatus.idle ? null : onShare,
              ),
            ),
            PopupMenuButton<String>(
              tooltip: l10n.moreOptions,
              icon: const Icon(Icons.more_horiz_rounded, size: 22),
              onSelected: (_) => onDelete(),
              itemBuilder: (context) => [
                PopupMenuItem(value: 'delete', child: Text(l10n.deleteEntry)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EditorBody extends ConsumerWidget {
  const _EditorBody({
    required this.entry,
    required this.focusBlockId,
    required this.onPickMood,
    required this.onAddBlock,
    required this.onOpenStyle,
    required this.onFillPhoto,
    required this.onBlockFocused,
    required this.fontTip,
  });

  final Entry entry;
  final GlobalKey fontTip;
  final String? focusBlockId;
  final VoidCallback onPickMood;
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
    final template = ref.watch(templateProvider(entry.templateId));
    final page = ref.watch(pageNumbersProvider).value?[entry.id];
    final isNew = entry.isEmpty && entry.blocks.length == 1;
    final blocks = entry.blocks;

    return Column(
      children: [
        Expanded(
          child: _BoundPage(
            backdrop: PageBackdrop(style: style),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (entry.coverPhotoId case final cover?)
                    PageCover(photoId: cover, frame: style.coverStyle)
                  else
                    DesignBanner(style: style),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.xxl,
                      Space.sm,
                      Space.screen,
                      Space.xxxl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _MoodAndTemplate(
                          mood: entry.mood,
                          templateName: template?.name,
                          onPickMood: onPickMood,
                        ),
                        const SizedBox(height: Space.sm),
                        PageTextField(
                          text: entry.title,
                          style: styles.title,
                          textAlign: styles.align,
                          hint: context.l10n.editorTitleHint,
                          hintStyle: styles.title.copyWith(color: styles.hint.color),
                          autofocus: isNew,
                          maxLines: 3,
                          minHeight: kTouchTarget,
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
                                        onCropPhoto: () => switch (block) {
                                          PhotoBlock b => recropPhoto(context, ref, args, b),
                                          _ => null,
                                        },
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
                  Padding(
                    padding: const EdgeInsets.only(bottom: Space.lg),
                    child: Text(
                      [
                        if (page != null) context.l10n.pageNumber(page),
                        context.l10n.dayNumber(dayOfYear(entry.entryDate)),
                      ].join(' · '),
                      textAlign: TextAlign.center,
                      style: scribbleStyle(styles.faded(0.75), size: 17),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _EditorToolbar(
          fontTip: fontTip,
          onPickMood: onPickMood,
          onOpenStyle: onOpenStyle,
          // New blocks go at the end of the page.
          onAddBlock: (block) => onAddBlock(block, null),
        ),
      ],
    );
  }
}

/// The page itself: a sheet with a bound left edge and a ribbon bookmark.
class _BoundPage extends StatelessWidget {
  const _BoundPage({required this.backdrop, required this.child});

  final Widget backdrop;
  final Widget child;

  /// Keeps lines a comfortable length on tablets.
  static const _maxWidth = 680.0;

  static const _shape = BorderRadius.horizontal(
    left: Radius.circular(8),
    right: Radius.circular(26),
  );

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: _shape,
                    boxShadow: [
                      BoxShadow(color: colors.track, offset: const Offset(-4, 0)),
                      const BoxShadow(
                        color: Color(0x0F1F2421),
                        blurRadius: 24,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned.fill(
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    borderRadius: _shape,
                    border: Border.all(color: colors.line),
                  ),
                  child: ClipRRect(
                    borderRadius: _shape,
                    child: Stack(
                      children: [
                        Positioned.fill(child: backdrop),
                        Positioned.fill(child: child),
                      ],
                    ),
                  ),
                ),
              ),
              const Positioned(right: 24, top: -6, child: RibbonBookmark()),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mood chip, and which template the page came from.
class _MoodAndTemplate extends StatelessWidget {
  const _MoodAndTemplate({
    required this.mood,
    required this.templateName,
    required this.onPickMood,
  });

  final int? mood;
  final String? templateName;
  final VoidCallback onPickMood;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Wrap(
      spacing: Space.sm,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ActionChip(
          avatar: mood == null ? Icon(Icons.mood_outlined, size: 18, color: colors.sage) : null,
          label: mood == null
              ? Text(l10n.addMood)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [const MoodDot(), Text(moodLabel(context, mood!))],
                ),
          backgroundColor: colors.sageTint,
          side: BorderSide.none,
          onPressed: onPickMood,
        ),
        if (templateName case final name?)
          Chip(label: Text(name), backgroundColor: colors.paper, side: BorderSide.none),
      ],
    );
  }
}

/// The dark pill above the keyboard: font, background, cover, photos, mood
/// and, in honey, adding a block.
class _EditorToolbar extends StatelessWidget {
  const _EditorToolbar({
    required this.fontTip,
    required this.onPickMood,
    required this.onAddBlock,
    required this.onOpenStyle,
  });

  final GlobalKey fontTip;
  final ValueChanged<StyleTab> onOpenStyle;
  final VoidCallback onPickMood;
  final ValueChanged<Block> onAddBlock;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.md),
      child: Material(
        color: colors.charcoal,
        shape: const StadiumBorder(),
        elevation: 6,
        shadowColor: const Color(0x59243029),
        child: IconTheme.merge(
          data: IconThemeData(color: colors.onCharcoal, size: 22),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CoachMark(
                  showcaseKey: fontTip,
                  scope: TipScopes.editor,
                  tip: Tip.font,
                  text: l10n.tipFont,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: l10n.fontAndInk,
                    color: colors.onCharcoal,
                    icon: const Icon(Icons.text_fields_rounded),
                    onPressed: () => onOpenStyle(StyleTab.font),
                  ),
                ),
                for (final (icon, label, tab) in [
                  (Icons.palette_outlined, l10n.tabBackground, StyleTab.background),
                  (Icons.panorama_outlined, l10n.coverPhoto, StyleTab.cover),
                  (Icons.add_photo_alternate_outlined, l10n.tabPhotos, StyleTab.photos),
                ])
                  IconButton(
                    tooltip: label,
                    color: colors.onCharcoal,
                    icon: Icon(icon),
                    onPressed: () => onOpenStyle(tab),
                  ),
                IconButton(
                  tooltip: l10n.addMood,
                  color: colors.onCharcoal,
                  icon: const Icon(Icons.mood_outlined),
                  onPressed: onPickMood,
                ),
                PopupMenuButton<Block Function()>(
                  tooltip: l10n.addBlock,
                  icon: const Icon(Icons.add_rounded, color: Color(0xFF1F2421)),
                  style: IconButton.styleFrom(
                    backgroundColor: colors.honey,
                    fixedSize: const Size.square(kTouchTarget),
                  ),
                  onSelected: (make) => onAddBlock(make()),
                  itemBuilder: (context) => [
                    _blockItem(Icons.notes_rounded, l10n.blockParagraph, ParagraphBlock.empty),
                    _blockItem(Icons.title_rounded, l10n.blockHeading, HeadingBlock.empty),
                    _blockItem(Icons.checklist_rounded, l10n.blockChecklist, ChecklistBlock.empty),
                    _blockItem(Icons.star_outline_rounded, l10n.blockRating, RatingBlock.empty),
                    _blockItem(Icons.pin_outlined, l10n.blockNumbers, StatsBlock.empty),
                    _blockItem(Icons.table_rows_outlined, l10n.blockTable, TableBlock.empty),
                    _blockItem(
                      Icons.horizontal_rule_rounded,
                      l10n.blockDivider,
                      DividerBlock.create,
                    ),
                  ],
                ),
              ],
            ),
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
