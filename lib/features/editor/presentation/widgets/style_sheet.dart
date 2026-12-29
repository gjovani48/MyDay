import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/page_fonts.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../l10n/l10n.dart';
import '../../../entries/application/default_style.dart';
import '../../../entries/data/blocks.dart';
import '../../../entries/data/entry_style.dart';
import '../../../entries/data/page_designs.dart';
import '../../../entries/data/page_palette.dart';
import '../../../entries/presentation/page_background.dart';
import '../../../entries/presentation/page_photo.dart';
import '../../../settings/application/settings_providers.dart';
import '../../../templates/application/template_providers.dart';
import '../../application/editor_controller.dart';
import '../../data/photo_picker.dart';
import '../photo_actions.dart';
import 'style_labels.dart';

enum StyleTab { font, background, cover, photos }

/// Half-height sheet for styling a page. The page stays visible above it and
/// changes as the user picks, which is the live preview.
Future<void> showStyleSheet(
  BuildContext context, {
  required EditorArgs args,
  required StyleTab tab,
  String? insertPhotosAfter,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    barrierColor: Colors.transparent,
    elevation: 12,
    builder: (_) => FractionallySizedBox(
      heightFactor: 0.5,
      child: _StyleSheet(args: args, tab: tab, insertPhotosAfter: insertPhotosAfter),
    ),
  );
}

class _StyleSheet extends ConsumerWidget {
  const _StyleSheet({required this.args, required this.tab, this.insertPhotosAfter});

  final EditorArgs args;
  final StyleTab tab;
  final String? insertPhotosAfter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    if (ref.watch(editorControllerProvider(args)).value == null) return const SizedBox.shrink();
    return DefaultTabController(
      length: StyleTab.values.length,
      initialIndex: tab.index,
      child: Column(
        children: [
          TabBar(
            labelPadding: EdgeInsets.zero,
            labelStyle: context.text.labelMedium,
            unselectedLabelStyle: context.text.labelMedium,
            tabs: [
              Tab(text: l10n.tabFont),
              Tab(text: l10n.tabBackground),
              Tab(text: l10n.tabCover),
              Tab(text: l10n.tabPhotos),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _FontTab(args),
                _BackgroundTab(args),
                _CoverTab(args),
                _PhotosTab(args, insertAfter: insertPhotosAfter),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _tabPadding = EdgeInsets.fromLTRB(Space.screen, Space.lg, Space.screen, Space.xxl);

/// "Save as my default style": new blank pages start with this page's font,
/// size, ink, background and cover frame. Says so once they do.
class _DefaultStyleButton extends ConsumerWidget {
  const _DefaultStyleButton(this.args);

  final EditorArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final style = ref.watch(editorControllerProvider(args)).requireValue.entry.style;
    final saved = ref.watch(savedDefaultStyleProvider).value ?? const EntryStyle();
    final isDefault = defaultStyleJson(style) == defaultStyleJson(saved);
    return Padding(
      padding: const EdgeInsets.only(top: Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Divider(height: 1, color: context.colors.line),
          const SizedBox(height: Space.lg),
          Semantics(
            liveRegion: true,
            child: OutlinedButton.icon(
              icon: Icon(isDefault ? Icons.check_rounded : Icons.bookmark_add_outlined, size: 18),
              label: Text(isDefault ? l10n.isDefaultStyle : l10n.saveDefaultStyle),
              onPressed: isDefault
                  ? null
                  : () => saveDefaultStyle(ref.read(settingsRepositoryProvider), style),
            ),
          ),
          const SizedBox(height: Space.sm),
          Text(l10n.saveDefaultStyleHelp, style: context.text.bodySmall),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.lg, bottom: Space.sm),
    child: Text(text, style: context.text.titleSmall),
  );
}

class _FontTab extends ConsumerWidget {
  const _FontTab(this.args);

  final EditorArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(editorControllerProvider(args).notifier);
    final style = ref.watch(editorControllerProvider(args)).requireValue.entry.style;

    return ListView(
      padding: _tabPadding,
      children: [
        Wrap(
          spacing: Space.sm,
          runSpacing: Space.sm,
          children: [
            for (final font in pageFonts)
              ChoiceChip(
                label: Text(
                  font,
                  style: pageFontStyle(font, fontSize: 16, color: context.colors.ink, height: 1.3),
                ),
                selected: style.font == font,
                showCheckmark: false,
                onSelected: (_) => controller.setStyle(style.withFont(font)),
              ),
          ],
        ),
        _Label(l10n.fontSize),
        Slider(
          value: style.fontSize,
          min: EntryStyle.minFontSize,
          max: EntryStyle.maxFontSize,
          divisions: (EntryStyle.maxFontSize - EntryStyle.minFontSize).round(),
          label: style.fontSize.round().toString(),
          semanticFormatterCallback: (v) => '${l10n.fontSize} ${v.round()}',
          onChanged: (v) => controller.setStyle(style.copyWith(fontSize: v)),
        ),
        _Label(l10n.inkColor),
        Wrap(
          children: [
            for (final MapEntry(key: id, value: ink) in pageInks.entries)
              if (isReadable(ink, style.background.behindText(ink)))
                _Swatch(
                  label: swatchLabel(l10n, id),
                  selected: style.ink == ink,
                  onTap: () => controller.setStyle(style.copyWith(ink: ink)),
                  child: ColoredBox(color: Color(ink)),
                ),
          ],
        ),
        const SizedBox(height: Space.sm),
        Text(l10n.inkHelp, style: context.text.bodySmall),
        _DefaultStyleButton(args),
      ],
    );
  }
}

class _BackgroundTab extends ConsumerWidget {
  const _BackgroundTab(this.args);

  final EditorArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(editorControllerProvider(args).notifier);
    final style = ref.watch(editorControllerProvider(args)).requireValue.entry.style;

    Widget swatch(String id, PageBackground background, {String? name}) => _Swatch(
      label: name ?? swatchLabel(l10n, id),
      selected: style.background == background,
      onTap: () => controller.setStyle(style.withBackground(background)),
      child: background.texture == 'lined'
          ? Stack(
              fit: StackFit.expand,
              children: [
                PageBackdrop(style: EntryStyle(background: background)),
                const Icon(Icons.notes_rounded, size: 20, color: Color(0x80503C28)),
              ],
            )
          : PageBackdrop(
              style: EntryStyle(background: background),
              scale: background.designId == null ? 0.5 : 0.15,
            ),
    );

    return ListView(
      padding: _tabPadding,
      children: [
        Text(l10n.backgroundPapers, style: context.text.titleSmall),
        const SizedBox(height: Space.sm),
        Wrap(children: [for (final t in pageTextures) swatch(t, PageBackground.paper(t))]),
        _Label(l10n.backgroundColors),
        Wrap(
          children: [
            for (final c in pageColors.entries) swatch(c.key, PageBackground.color(c.value)),
          ],
        ),
        _Label(l10n.backgroundGradients),
        Wrap(
          children: [for (final id in pageGradients.keys) swatch(id, PageBackground.gradient(id))],
        ),
        _Label(l10n.backgroundDesigns),
        Wrap(
          children: [
            for (final id in pageDesigns.keys)
              swatch(
                id,
                PageBackground.design(id),
                // Named after the template it comes from.
                name: ref.watch(templateProvider(id))?.name,
              ),
          ],
        ),
        _Label(l10n.backgroundPhoto),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            icon: const Icon(Icons.photo_library_outlined, size: 18),
            label: Text(l10n.fromGallery),
            onPressed: () => runPhotoAction(context, () async {
              final path = await ref.read(photoPickerProvider).pickOne();
              if (path != null) await controller.setBackgroundPhoto(path);
            }),
          ),
        ),
        _DefaultStyleButton(args),
      ],
    );
  }
}

class _CoverTab extends ConsumerWidget {
  const _CoverTab(this.args);

  final EditorArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(editorControllerProvider(args).notifier);
    final entry = ref.watch(editorControllerProvider(args)).requireValue.entry;
    final picker = ref.read(photoPickerProvider);
    final title = l10n.coverPhoto;

    Future<void> cropAndSet(String? original) async {
      if (original == null) return;
      final cropped = await picker.cropCover(original, title: title);
      if (cropped == null) return;
      await controller.setCover(croppedPath: cropped, originalPath: original);
    }

    return ListView(
      padding: _tabPadding,
      children: [
        if (entry.coverPhotoId case final cover?) ...[
          Center(
            child: SizedBox(
              height: 110,
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.card),
                  child: PagePhoto(photoId: cover, label: l10n.coverPhoto),
                ),
              ),
            ),
          ),
          const SizedBox(height: Space.md),
          Wrap(
            spacing: Space.sm,
            alignment: WrapAlignment.center,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.crop_rounded, size: 18),
                label: Text(l10n.coverReposition),
                onPressed: () => runPhotoAction(
                  context,
                  () async => cropAndSet(await controller.coverOriginalPath()),
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                label: Text(l10n.coverRemove),
                onPressed: controller.removeCover,
              ),
            ],
          ),
          _Label(l10n.coverFrame),
          Wrap(
            spacing: Space.sm,
            children: [
              for (final frame in CoverStyle.values)
                ChoiceChip(
                  label: Text(coverStyleLabel(l10n, frame)),
                  selected: entry.style.coverStyle == frame,
                  onSelected: (_) => controller.setStyle(entry.style.copyWith(coverStyle: frame)),
                ),
            ],
          ),
          _Label(l10n.coverChange),
        ],
        _PhotoSourceButtons(
          onGallery: () => runPhotoAction(context, () async => cropAndSet(await picker.pickOne())),
          onCamera: () =>
              runPhotoAction(context, () async => cropAndSet(await picker.pickOne(camera: true))),
        ),
        _DefaultStyleButton(args),
      ],
    );
  }
}

class _PhotosTab extends ConsumerWidget {
  const _PhotosTab(this.args, {this.insertAfter});

  final EditorArgs args;
  final String? insertAfter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final controller = ref.read(editorControllerProvider(args).notifier);
    final entry = ref.watch(editorControllerProvider(args)).requireValue.entry;
    final photos = entry.blocks.whereType<PhotoBlock>().where((b) => b.hasPhoto).toList();

    return ListView(
      padding: _tabPadding,
      children: [
        _PhotoSourceButtons(
          onGallery: () => addPagePhotos(context, ref, args, afterId: insertAfter),
          onCamera: () => addPagePhotos(context, ref, args, camera: true, afterId: insertAfter),
        ),
        const SizedBox(height: Space.lg),
        if (photos.isEmpty) Text(l10n.noPhotosYet, style: context.text.bodySmall),
        for (final photo in photos)
          Padding(
            key: ValueKey(photo.id),
            padding: const EdgeInsets.only(bottom: Space.sm),
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 56,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(Radii.card),
                    child: PagePhoto(
                      photoId: photo.photoId,
                      label: photo.caption.isEmpty ? l10n.photo : photo.caption,
                    ),
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FilterChip(
                      label: Text(l10n.photoHalfWidth),
                      selected: photo.halfWidth,
                      onSelected: (half) => controller.updateBlock(photo.copyWith(halfWidth: half)),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l10n.photoCrop,
                  icon: const Icon(Icons.crop_rotate_rounded),
                  onPressed: () => recropPhoto(context, ref, args, photo),
                ),
                IconButton(
                  tooltip: l10n.blockRemove,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: () => controller.removeBlock(photo.id),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PhotoSourceButtons extends StatelessWidget {
  const _PhotoSourceButtons({required this.onGallery, required this.onCamera});

  final VoidCallback onGallery;
  final VoidCallback onCamera;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      spacing: Space.sm,
      runSpacing: Space.sm,
      children: [
        OutlinedButton.icon(
          icon: const Icon(Icons.photo_library_outlined, size: 18),
          label: Text(l10n.fromGallery),
          onPressed: onGallery,
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.photo_camera_outlined, size: 18),
          label: Text(l10n.takePhoto),
          onPressed: onCamera,
        ),
      ],
    );
  }
}

/// A round 40 px sample inside a 48 px touch target.
class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.child,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: kTouchTarget / 2,
          child: SizedBox.square(
            dimension: kTouchTarget,
            child: Padding(
              padding: const EdgeInsets.all(Space.xs),
              child: DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: selected ? colors.charcoal : colors.line,
                    width: selected ? 3 : 1,
                  ),
                ),
                child: ClipOval(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
