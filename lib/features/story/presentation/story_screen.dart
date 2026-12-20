import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../../entries/data/entry.dart';
import '../application/story_capture.dart';
import '../application/story_providers.dart';
import '../data/story_content.dart';
import '../data/story_sharer.dart';
import 'story_canvas.dart';

/// Preview a page as a 9:16 story, choose what it shows, then share or save
/// it. Always dark, so the story stands out.
class StoryScreen extends ConsumerWidget {
  const StoryScreen({super.key, required this.entryId});

  final String entryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(storyEntryProvider(entryId));
    return Theme(
      data: AppTheme.dark(),
      child: Builder(
        builder: (context) => Scaffold(
          appBar: AppBar(title: Text(context.l10n.shareStory), centerTitle: true),
          body: switch (async) {
            AsyncData(value: final entry?) => _StoryEditor(entry: entry),
            AsyncData() || AsyncError() => Center(child: Text(context.l10n.loadError)),
            _ => const Center(child: CircularProgressIndicator()),
          },
        ),
      ),
    );
  }
}

class _StoryEditor extends ConsumerStatefulWidget {
  const _StoryEditor({required this.entry});

  final Entry entry;

  @override
  ConsumerState<_StoryEditor> createState() => _StoryEditorState();
}

class _StoryEditorState extends ConsumerState<_StoryEditor> {
  late final _layouts = storyLayouts(widget.entry);
  late final _quotes = storyQuotes(widget.entry);
  late final _keys = {for (final l in _layouts) l: GlobalKey()};
  final _pages = PageController(viewportFraction: 0.82);
  final _shareKey = GlobalKey();

  var _options = const StoryOptions();
  var _index = 0;
  var _busy = false;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// Makes the image and passes it to [use], blocking double taps.
  Future<void> _export(Future<String?> Function(Uint8List png) use) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = context.l10n.storyFailed;
    setState(() => _busy = true);
    String? message;
    try {
      message = await use(await captureStory(_keys[_layouts[_index]]!));
    } catch (_) {
      // Shown to the user; never logged, since it's about their page.
      message = failed;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() {
    final l10n = context.l10n;
    return _export((png) async {
      final saved = await ref.read(storySharerProvider).saveToPhotos(png);
      return saved ? l10n.storySaved : l10n.storyNoAccess;
    });
  }

  Future<void> _share() => _export((png) async {
    final box = _shareKey.currentContext?.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    await ref.read(storySharerProvider).share(png, origin: origin);
    return null;
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return SafeArea(
      child: Column(
        children: [
          Expanded(
            child: PageView(
              controller: _pages,
              // The image is taken from the page on screen, so stay on it.
              physics: _busy ? const NeverScrollableScrollPhysics() : null,
              onPageChanged: (i) => setState(() => _index = i),
              children: [
                for (final layout in _layouts)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                    child: Semantics(
                      label: l10n.storyPreviewOf(_layoutLabel(l10n, layout)),
                      excludeSemantics: true,
                      child: FittedBox(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(Radii.card),
                          child: RepaintBoundary(
                            key: _keys[layout],
                            child: StoryCanvas(
                              entry: widget.entry,
                              layout: layout,
                              options: _options,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          Text(_layoutLabel(l10n, _layouts[_index]), style: context.text.labelMedium),
          const SizedBox(height: Space.sm),
          ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _layouts.length; i++)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: Space.xs),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _index ? colors.coral : colors.line,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: Space.sm),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.screen),
            child: Wrap(
              spacing: Space.sm,
              alignment: WrapAlignment.center,
              children: [
                FilterChip(
                  label: Text(l10n.storyDate),
                  selected: _options.showDate,
                  onSelected: (on) => setState(() => _options = _options.copyWith(showDate: on)),
                ),
                if (widget.entry.mood != null)
                  FilterChip(
                    label: Text(l10n.storyMood),
                    selected: _options.showMood,
                    onSelected: (on) => setState(() => _options = _options.copyWith(showMood: on)),
                  ),
                FilterChip(
                  label: Text(l10n.storyTag),
                  selected: _options.showTag,
                  onSelected: (on) => setState(() => _options = _options.copyWith(showTag: on)),
                ),
                if (_layouts[_index] == StoryLayout.coverAndQuote && _quotes.length > 1)
                  ActionChip(
                    avatar: const Icon(Icons.refresh_rounded, size: 18),
                    label: Text(l10n.storyNextQuote),
                    onPressed: () => setState(
                      () => _options = _options.copyWith(
                        quoteIndex: (_options.quoteIndex + 1) % _quotes.length,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.screen, Space.md, Space.screen, Space.lg),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : _save,
                    icon: const Icon(Icons.download_rounded, size: 20),
                    label: Text(l10n.storySave),
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: FilledButton.icon(
                    key: _shareKey,
                    onPressed: _busy ? null : _share,
                    icon: const Icon(Icons.ios_share_rounded, size: 20),
                    label: Text(l10n.storyShare),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

String _layoutLabel(AppLocalizations l10n, StoryLayout layout) => switch (layout) {
  StoryLayout.coverAndQuote => l10n.storyCoverAndQuote,
  StoryLayout.fullPage => l10n.storyFullPage,
  StoryLayout.collage => l10n.storyCollage,
};
