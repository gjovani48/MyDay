import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../data/entry_style.dart';
import 'page_photo.dart';

/// The 16:9 cover photo at the top of a page, in its frame.
class PageCover extends StatelessWidget {
  const PageCover({super.key, required this.photoId, required this.frame});

  final String photoId;
  final CoverStyle frame;

  @override
  Widget build(BuildContext context) {
    final photo = AspectRatio(
      aspectRatio: 16 / 9,
      child: PagePhoto(photoId: photoId, label: context.l10n.coverPhoto),
    );
    return switch (frame) {
      CoverStyle.full => photo,
      CoverStyle.rounded => Padding(
        padding: const EdgeInsets.fromLTRB(Space.screen, Space.sm, Space.screen, 0),
        child: ClipRRect(borderRadius: BorderRadius.circular(Radii.card), child: photo),
      ),
      CoverStyle.polaroid => Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xxl, vertical: Space.lg),
        child: Transform.rotate(
          angle: -0.02,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.sm, Space.xxl),
              child: photo,
            ),
          ),
        ),
      ),
    };
  }
}
