import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../application/entries_providers.dart';
import '../data/photo_repository.dart';

/// Shows a stored photo, decoded no larger than it appears on screen so a
/// page full of photos stays light on memory.
class PagePhoto extends ConsumerWidget {
  const PagePhoto({super.key, required this.photoId, this.label, this.fit = BoxFit.cover});

  final String photoId;

  /// Read out by screen readers. Null marks the photo as decoration.
  final String? label;
  final BoxFit fit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final documents = ref.watch(documentsDirProvider).value;
    const missing = AspectRatio(
      aspectRatio: 16 / 9,
      child: ColoredBox(
        color: Color(0x14000000),
        child: Center(child: Icon(Icons.image_not_supported_outlined)),
      ),
    );
    if (documents == null) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) => Image.file(
        PhotoRepository.fileIn(documents, photoId),
        width: box.maxWidth.isFinite ? box.maxWidth : null,
        height: box.hasTightHeight ? box.maxHeight : null,
        fit: fit,
        cacheWidth: box.maxWidth.isFinite && box.maxWidth > 0
            ? (box.maxWidth * MediaQuery.devicePixelRatioOf(context)).round()
            : null,
        gaplessPlayback: true,
        semanticLabel: label,
        excludeFromSemantics: label == null,
        errorBuilder: (_, _, _) => missing,
      ),
    );
  }
}
