import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../entries/data/blocks.dart';
import '../../../entries/presentation/page_photo.dart';
import '../../../entries/presentation/page_text_styles.dart';

/// Callbacks a block uses to change the page.
class BlockActions {
  const BlockActions({
    required this.onChanged,
    required this.onRemove,
    required this.onMove,
    required this.onPickPhoto,
  });

  /// Asks for a photo to put into this (photo) block.
  final VoidCallback onPickPhoto;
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
        hint: l10n.editorBodyHint,
        hintStyle: styles.hint,
        autofocus: autofocus,
        onChanged: (t) => actions.onChanged(b.copyWith(text: t)),
      ),
      HeadingBlock b => PageTextField(
        text: b.text,
        style: styles.heading,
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
      UnknownBlock _ => const SizedBox.shrink(),
    };

    if (!showMenu) return content;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: content),
        _BlockMenu(
          ink: styles.body.color!,
          photo: switch (block) {
            PhotoBlock b when b.hasPhoto => b,
            _ => null,
          },
          onChanged: actions.onChanged,
          canMoveUp: canMoveUp,
          canMoveDown: canMoveDown,
          onRemove: actions.onRemove,
          onMove: actions.onMove,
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
      maxLines: widget.maxLines,
      minLines: 1,
      keyboardType: widget.maxLines == 1 ? TextInputType.text : TextInputType.multiline,
      textInputAction: widget.textInputAction,
      textCapitalization: TextCapitalization.sentences,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      cursorColor: context.colors.coral,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: widget.hintStyle,
        filled: false,
        isCollapsed: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        contentPadding: EdgeInsets.zero,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(block.prompt, style: styles.body.copyWith(fontWeight: FontWeight.w700)),
          PageTextField(
            text: block.answer,
            style: styles.body,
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
                side: BorderSide(color: ink.withValues(alpha: 0.6), width: 1.5),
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
                  style: widget.styles.body.copyWith(
                    decoration: item.checked ? TextDecoration.lineThrough : null,
                    color: item.checked ? ink.withValues(alpha: 0.5) : ink,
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
                icon: Icon(Icons.close_rounded, size: 18, color: ink.withValues(alpha: 0.5)),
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
          style: styles.body.copyWith(fontWeight: FontWeight.w700),
          hint: l10n.editorRatingHint,
          hintStyle: styles.hint,
          maxLines: 1,
          onChanged: (t) => onChanged(block.copyWith(label: t)),
        ),
        Semantics(
          label: l10n.ratingValue(block.value),
          container: true,
          child: Row(
            children: [
              for (var star = 1; star <= 5; star++)
                IconButton(
                  tooltip: l10n.setRating(star),
                  icon: Icon(
                    star <= block.value ? Icons.star_rounded : Icons.star_outline_rounded,
                    color: star <= block.value
                        ? context.colors.honey
                        : styles.body.color!.withValues(alpha: 0.4),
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
    final ink = styles.body.color!;
    final radius = BorderRadius.circular(Radii.card);

    final Widget content = block.hasPhoto
        ? Column(
            children: [
              ClipRRect(
                borderRadius: radius,
                child: PagePhoto(
                  photoId: block.photoId,
                  label: block.caption.trim().isEmpty ? l10n.photo : block.caption,
                ),
              ),
              const SizedBox(height: Space.xs),
              PageTextField(
                text: block.caption,
                style: styles.caption,
                hint: l10n.photoCaptionHint,
                hintStyle: styles.caption.copyWith(color: styles.hint.color),
                textAlign: TextAlign.center,
                onChanged: (t) => actions.onChanged(block.copyWith(caption: t)),
              ),
            ],
          )
        : Material(
            color: ink.withValues(alpha: 0.06),
            shape: RoundedRectangleBorder(
              borderRadius: radius,
              side: BorderSide(color: ink.withValues(alpha: 0.3)),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: actions.onPickPhoto,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 120),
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
          );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Center(
        child: FractionallySizedBox(widthFactor: block.halfWidth ? 0.5 : 1, child: content),
      ),
    );
  }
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
  });

  final Color ink;

  /// The block, if it's a photo: adds the full or half width choice.
  final PhotoBlock? photo;
  final ValueChanged<Block> onChanged;
  final bool canMoveUp;
  final bool canMoveDown;
  final VoidCallback onRemove;
  final void Function(int) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<String>(
      tooltip: l10n.blockOptions,
      icon: Icon(Icons.more_vert_rounded, size: 20, color: ink.withValues(alpha: 0.6)),
      onSelected: (value) => switch (value) {
        'up' => onMove(-1),
        'down' => onMove(1),
        'width' => onChanged(photo!.copyWith(halfWidth: !photo!.halfWidth)),
        _ => onRemove(),
      },
      itemBuilder: (context) => [
        if (photo case final photo?)
          PopupMenuItem(
            value: 'width',
            child: Text(photo.halfWidth ? l10n.photoFullWidth : l10n.photoHalfWidth),
          ),
        PopupMenuItem(value: 'up', enabled: canMoveUp, child: Text(l10n.blockMoveUp)),
        PopupMenuItem(value: 'down', enabled: canMoveDown, child: Text(l10n.blockMoveDown)),
        PopupMenuItem(value: 'remove', child: Text(l10n.blockRemove)),
      ],
    );
  }
}
