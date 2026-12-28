import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../entries/data/blocks.dart';
import '../../../entries/data/page_palette.dart';
import '../../../entries/presentation/data_blocks.dart';
import '../../../entries/presentation/page_photo.dart';
import '../../../entries/presentation/page_text_styles.dart';
import '../../../entries/presentation/photo_frame.dart';

/// Callbacks a block uses to change the page.
class BlockActions {
  const BlockActions({
    required this.onChanged,
    required this.onRemove,
    required this.onMove,
    required this.onPickPhoto,
    required this.onCropPhoto,
  });

  /// Asks for a photo to put into this (photo) block, or to replace its photo.
  final VoidCallback onPickPhoto;

  /// Crops or rotates this (photo) block's photo again.
  final VoidCallback onCropPhoto;
  final ValueChanged<Block> onChanged;
  final VoidCallback onRemove;
  final void Function(int direction) onMove;
}

/// Shows the right editor widget for any block.
class BlockView extends StatelessWidget {
  const BlockView({
    super.key,
    required this.block,
    required this.styles,
    required this.actions,
    required this.showMenu,
    required this.canMoveUp,
    required this.canMoveDown,
    this.autofocus = false,
  });

  final Block block;
  final PageTextStyles styles;
  final BlockActions actions;

  /// Whether to show the ⋮ menu (hidden when the page has only one block).
  final bool showMenu;
  final bool canMoveUp;
  final bool canMoveDown;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final content = switch (block) {
      ParagraphBlock b => PageTextField(
        text: b.text,
        style: styles.body,
        textAlign: styles.align,
        hint: l10n.editorBodyHint,
        hintStyle: styles.hint,
        autofocus: autofocus,
        onChanged: (t) => actions.onChanged(b.copyWith(text: t)),
      ),
      HeadingBlock b => PageTextField(
        text: b.text,
        style: styles.heading,
        textAlign: styles.align,
        hint: l10n.editorHeadingHint,
        hintStyle: styles.heading.copyWith(color: styles.hint.color),
        autofocus: autofocus,
        maxLines: 2,
        onChanged: (t) => actions.onChanged(b.copyWith(text: t)),
      ),
      PromptBlock b => _PromptView(block: b, styles: styles, actions: actions),
      ChecklistBlock b => ChecklistView(
        block: b,
        styles: styles,
        autofocus: autofocus,
        onChanged: actions.onChanged,
      ),
      RatingBlock b => RatingView(block: b, styles: styles, onChanged: actions.onChanged),
      DividerBlock _ => Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.lg),
        child: Divider(color: styles.body.color!.withValues(alpha: 0.3), thickness: 1.5),
      ),
      PhotoBlock b => _PhotoView(block: b, styles: styles, actions: actions),
      StatsBlock b => _StatsView(block: b, styles: styles, onChanged: actions.onChanged),
      TableBlock b => _TableView(block: b, styles: styles, onChanged: actions.onChanged),
      HoursBlock b => HoursGrid(
        block: b,
        styles: styles,
        onTapHour: (hour) => actions.onChanged(b.next(hour)),
      ),
      UnknownBlock _ => const SizedBox.shrink(),
    };

    if (!showMenu) return content;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: content),
        _BlockMenu(
          ink: styles.faded(0.6, minimum: minIconContrast),
          photo: switch (block) {
            PhotoBlock b when b.hasPhoto => b,
            _ => null,
          },
          onChanged: actions.onChanged,
          canMoveUp: canMoveUp,
          canMoveDown: canMoveDown,
          onRemove: actions.onRemove,
          onMove: actions.onMove,
          onCrop: actions.onCropPhoto,
          onReplace: actions.onPickPhoto,
        ),
      ],
    );
  }
}

/// A borderless text field that owns its controller, so typing doesn't
/// lose the cursor when the page rebuilds.
class PageTextField extends StatefulWidget {
  const PageTextField({
    super.key,
    required this.text,
    required this.style,
    required this.onChanged,
    this.hint,
    this.hintStyle,
    this.autofocus = false,
    this.maxLines,
    this.textInputAction,
    this.onSubmitted,
    this.focusNode,
    this.textAlign = TextAlign.start,
    this.minHeight,
  });

  final String text;
  final TextStyle style;
  final ValueChanged<String> onChanged;
  final String? hint;
  final TextStyle? hintStyle;
  final bool autofocus;

  /// Null grows with the text.
  final int? maxLines;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final TextAlign textAlign;

  /// Makes the field at least this tall, with the text centred in it, so a
  /// one-line field is as easy to tap as the controls beside it.
  final double? minHeight;

  @override
  State<PageTextField> createState() => _PageTextFieldState();
}

class _PageTextFieldState extends State<PageTextField> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void didUpdateWidget(PageTextField old) {
    super.didUpdateWidget(old);
    // Only take outside changes (e.g. a restored draft), not our own typing.
    if (widget.text != _controller.text && widget.text != old.text) {
      _controller.text = widget.text;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      style: widget.style,
      textAlign: widget.textAlign,
      textAlignVertical: widget.minHeight == null ? null : TextAlignVertical.center,
      maxLines: widget.maxLines,
      minLines: 1,
      keyboardType: widget.maxLines == 1 ? TextInputType.text : TextInputType.multiline,
      textInputAction: widget.textInputAction,
      textCapitalization: TextCapitalization.sentences,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      cursorColor: widget.style.color,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: widget.hintStyle,
        filled: false,
        isCollapsed: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
        constraints: widget.minHeight == null ? null : BoxConstraints(minHeight: widget.minHeight!),
      ),
    );
  }
}

class _PromptView extends StatelessWidget {
  const _PromptView({required this.block, required this.styles, required this.actions});

  final PromptBlock block;
  final PageTextStyles styles;
  final BlockActions actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      // Rounded up to a whole line, which leaves a gap before the next prompt.
      padding: const EdgeInsets.only(bottom: Space.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(block.prompt, style: styles.question, textAlign: styles.align),
          PageTextField(
            text: block.answer,
            style: styles.body,
            textAlign: styles.align,
            hint: context.l10n.editorAnswerHint,
            hintStyle: styles.hint,
            onChanged: (t) => actions.onChanged(block.copyWith(answer: t)),
          ),
        ],
      ),
    );
  }
}

/// Tick boxes with text. Return on the keyboard adds the next item.
class ChecklistView extends StatefulWidget {
  const ChecklistView({
    super.key,
    required this.block,
    required this.styles,
    required this.onChanged,
    this.autofocus = false,
  });

  final ChecklistBlock block;
  final PageTextStyles styles;
  final ValueChanged<Block> onChanged;
  final bool autofocus;

  @override
  State<ChecklistView> createState() => _ChecklistViewState();
}

class _ChecklistViewState extends State<ChecklistView> {
  final _focusNodes = <String, FocusNode>{};
  String? _focusItemId;

  FocusNode _nodeFor(String id) => _focusNodes.putIfAbsent(id, FocusNode.new);

  @override
  void dispose() {
    for (final node in _focusNodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  void _update(List<ChecklistItem> items) => widget.onChanged(widget.block.copyWith(items: items));

  void _addAfter(int index) {
    final item = ChecklistItem.empty();
    final items = [...widget.block.items]..insert(index + 1, item);
    _focusItemId = item.id;
    _update(items);
  }

  void _remove(int index) {
    final items = [...widget.block.items]..removeAt(index);
    if (items.isEmpty) items.add(ChecklistItem.empty());
    _update(items);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = widget.block.items;
    final ink = widget.styles.body.color!;

    if (_focusItemId case final id?) {
      // Focus the item just added once it's on screen.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _focusNodes[id]?.requestFocus();
      });
      _focusItemId = null;
    }

    return Column(
      children: [
        for (final (i, item) in items.indexed)
          Row(
            key: ValueKey(item.id),
            children: [
              Checkbox(
                value: item.checked,
                activeColor: context.colors.sage,
                side: BorderSide(
                  color: widget.styles.faded(0.6, minimum: minIconContrast),
                  width: 1.5,
                ),
                semanticLabel: l10n.checklistItemDone,
                onChanged: (v) => _update([
                  for (final it in items) it.id == item.id ? it.copyWith(checked: v ?? false) : it,
                ]),
              ),
              Expanded(
                child: PageTextField(
                  text: item.text,
                  focusNode: _nodeFor(item.id),
                  autofocus: widget.autofocus && i == 0,
                  maxLines: 1,
                  minHeight: kTouchTarget,
                  style: widget.styles.body.copyWith(
                    decoration: item.checked ? TextDecoration.lineThrough : null,
                    color: item.checked ? widget.styles.faded(0.5) : ink,
                  ),
                  hint: l10n.editorChecklistHint,
                  hintStyle: widget.styles.hint,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) => _addAfter(i),
                  onChanged: (t) => _update([
                    for (final it in items) it.id == item.id ? it.copyWith(text: t) : it,
                  ]),
                ),
              ),
              IconButton(
                tooltip: l10n.removeChecklistItem,
                icon: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: widget.styles.faded(0.5, minimum: minIconContrast),
                ),
                onPressed: () => _remove(i),
              ),
            ],
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => _addAfter(items.length - 1),
            style: TextButton.styleFrom(foregroundColor: ink),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: Text(l10n.addChecklistItem),
          ),
        ),
      ],
    );
  }
}

/// A label and five stars.
class RatingView extends StatelessWidget {
  const RatingView({super.key, required this.block, required this.styles, required this.onChanged});

  final RatingBlock block;
  final PageTextStyles styles;
  final ValueChanged<Block> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PageTextField(
          text: block.label,
          style: styles.question,
          hint: l10n.editorRatingHint,
          hintStyle: styles.hint,
          maxLines: 1,
          onChanged: (t) => onChanged(block.copyWith(label: t)),
        ),
        Semantics(
          label: l10n.ratingValue(block.value),
          container: true,
          // Wraps on small phones, so the stars stay big enough to tap.
          child: Wrap(
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  tooltip: l10n.setRating(star),
                  icon: Icon(
                    star <= block.value ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: star <= block.value
                        ? context.colors.honey
                        : styles.faded(0.4, minimum: minIconContrast),
                  ),
                  // Tapping the current star again clears the rating.
                  onPressed: () => onChanged(block.copyWith(value: star == block.value ? 0 : star)),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A photo with its caption, or an "Add photo" box while it's empty.
class _PhotoView extends StatelessWidget {
  const _PhotoView({required this.block, required this.styles, required this.actions});

  final PhotoBlock block;
  final PageTextStyles styles;
  final BlockActions actions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isPolaroid = block.shape == PhotoShape.polaroid;
    final captionStyle = isPolaroid ? PhotoFrame.captionStyle : styles.caption;
    // An empty polaroid is white, whatever the page's ink.
    final ink = isPolaroid ? captionStyle.color! : styles.body.color!;

    final content = PhotoFrame(
      block: block,
      photo: block.hasPhoto
          ? PagePhoto(
              photoId: block.photoId,
              label: block.caption.trim().isEmpty ? l10n.photo : block.caption,
            )
          : Material(
              color: ink.withValues(alpha: 0.1),
              child: InkWell(
                onTap: actions.onPickPhoto,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: block.shape == PhotoShape.arch ? 200 : 120,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add_a_photo_outlined, color: ink),
                        const SizedBox(height: Space.xs),
                        Text(l10n.addPhoto, style: context.text.labelMedium?.copyWith(color: ink)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
      caption: block.hasPhoto
          ? PageTextField(
              text: block.caption,
              style: captionStyle,
              hint: l10n.photoCaptionHint,
              hintStyle: captionStyle.copyWith(
                // A polaroid's caption is on its white frame.
                color: isPolaroid
                    ? ink.withValues(alpha: readableAlpha(ink.toARGB32(), const [0xFFFFFFFF], 0.5))
                    : styles.faded(0.5),
              ),
              textAlign: TextAlign.center,
              onChanged: (t) => actions.onChanged(block.copyWith(caption: t)),
            )
          : null,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Center(
        child: FractionallySizedBox(widthFactor: block.halfWidth ? 0.5 : 1, child: content),
      ),
    );
  }
}

/// Numbers side by side; both the number and its name can be changed.
class _StatsView extends StatelessWidget {
  const _StatsView({required this.block, required this.styles, required this.onChanged});

  final StatsBlock block;
  final PageTextStyles styles;
  final ValueChanged<Block> onChanged;

  void _set(int index, {String? value, String? label}) => onChanged(
    block.copyWith(
      items: [
        for (final (i, item) in block.items.indexed)
          i == index ? (value: value ?? item.value, label: label ?? item.label) : item,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final items = block.items;
    return Column(
      children: [
        StatsLayout(
          styles: styles,
          count: items.length,
          tilePadding: const EdgeInsets.symmetric(horizontal: 10),
          value: (i) => Semantics(
            label: items[i].label,
            child: PageTextField(
              text: items[i].value,
              style: styles.figure,
              hint: '–',
              hintStyle: styles.figure.copyWith(color: styles.hint.color),
              maxLines: 1,
              minHeight: kTouchTarget,
              textInputAction: TextInputAction.next,
              onChanged: (t) => _set(i, value: t),
            ),
          ),
          label: (i) => PageTextField(
            text: items[i].label,
            style: styles.label,
            hint: l10n.statLabelHint,
            hintStyle: styles.label.copyWith(color: styles.hint.color),
            maxLines: 2,
            minHeight: kTouchTarget,
            onChanged: (t) => _set(i, label: t),
          ),
        ),
        _AddRemoveRow(
          ink: styles.body.color!,
          addLabel: l10n.addNumber,
          removeLabel: l10n.removeLastNumber,
          onAdd: items.length >= StatsBlock.maxItems
              ? null
              : () => onChanged(block.copyWith(items: [...items, (value: '', label: '')])),
          onRemove: items.length <= 1
              ? null
              : () => onChanged(block.copyWith(items: items.sublist(0, items.length - 1))),
        ),
      ],
    );
  }
}

class _TableView extends StatelessWidget {
  const _TableView({required this.block, required this.styles, required this.onChanged});

  final TableBlock block;
  final PageTextStyles styles;
  final ValueChanged<Block> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rows = block.rows;
    return Column(
      children: [
        TableLayout(
          block: block,
          styles: styles,
          header: (column) => PageTextField(
            text: block.columns[column],
            style: styles.label,
            hint: l10n.tableColumnHint,
            hintStyle: styles.label.copyWith(color: styles.hint.color),
            maxLines: 1,
            onChanged: (t) => onChanged(
              block.copyWith(
                columns: [for (final (c, name) in block.columns.indexed) c == column ? t : name],
              ),
            ),
          ),
          cell: (row, column) => Semantics(
            label: block.columns[column],
            child: PageTextField(
              text: block.cell(row, column),
              style: styles.body,
              hint: '–',
              hintStyle: styles.hint,
              onChanged: (t) => onChanged(block.withCell(row, column, t)),
            ),
          ),
        ),
        _AddRemoveRow(
          ink: styles.body.color!,
          addLabel: l10n.addRow,
          removeLabel: l10n.removeLastRow,
          onAdd: () =>
              onChanged(block.copyWith(rows: [...rows, List.filled(block.columns.length, '')])),
          onRemove: rows.length <= 1
              ? null
              : () => onChanged(block.copyWith(rows: rows.sublist(0, rows.length - 1))),
        ),
      ],
    );
  }
}

/// Add and Remove last, under numbers and tables.
class _AddRemoveRow extends StatelessWidget {
  const _AddRemoveRow({
    required this.ink,
    required this.addLabel,
    required this.removeLabel,
    required this.onAdd,
    required this.onRemove,
  });

  final Color ink;
  final String addLabel;
  final String removeLabel;
  final VoidCallback? onAdd;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Flexible(
        child: TextButton.icon(
          onPressed: onAdd,
          style: TextButton.styleFrom(
            foregroundColor: ink,
            disabledForegroundColor: ink.withValues(alpha: 0.4),
          ),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: Text(addLabel),
        ),
      ),
      IconButton(
        tooltip: removeLabel,
        onPressed: onRemove,
        color: ink,
        disabledColor: ink.withValues(alpha: 0.4),
        icon: const Icon(Icons.remove_rounded, size: 18),
      ),
    ],
  );
}

class _BlockMenu extends StatelessWidget {
  const _BlockMenu({
    required this.ink,
    required this.photo,
    required this.onChanged,
    required this.canMoveUp,
    required this.canMoveDown,
    required this.onRemove,
    required this.onMove,
    required this.onCrop,
    required this.onReplace,
  });

  final Color ink;

  /// The block, if it's a photo: adds the full or half width choice.
  final PhotoBlock? photo;
  final ValueChanged<Block> onChanged;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onRemove;
  final void Function(int) onMove;
  final VoidCallback onCrop;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<String>(
      tooltip: l10n.blockOptions,
      icon: Icon(Icons.more_vert_rounded, size: 20, color: ink),
      onSelected: (value) => switch (value) {
        'crop' => onCrop(),
        'replace' => onReplace(),
        'up' => onMove(-1),
        'down' => onMove(1),
        'width' => onChanged(photo!.copyWith(halfWidth: !photo!.halfWidth)),
        'shape' => onChanged(
          photo!.copyWith(
            shape: PhotoShape.values[(photo!.shape.index + 1) % PhotoShape.values.length],
          ),
        ),
        _ => onRemove(),
      },
      itemBuilder: (context) => [
        if (photo case final photo?)
          PopupMenuItem(
            value: 'width',
            child: Text(photo.halfWidth ? l10n.photoFullWidth : l10n.photoHalfWidth),
          ),
        if (photo != null) ...[
          PopupMenuItem(value: 'crop', child: Text(l10n.photoCrop)),
          PopupMenuItem(value: 'replace', child: Text(l10n.photoReplace)),
          PopupMenuItem(value: 'shape', child: Text(l10n.photoNextFrame)),
        ],
        PopupMenuItem(value: 'up', enabled: canMoveUp, child: Text(l10n.blockMoveUp)),
        PopupMenuItem(value: 'down', enabled: canMoveDown, child: Text(l10n.blockMoveDown)),
        PopupMenuItem(value: 'remove', child: Text(l10n.blockRemove)),
      ],
    );
  }
}
