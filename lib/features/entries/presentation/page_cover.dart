import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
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
        child: ClipRRect(borderRadius: BorderRadius.circular(Radii.photo), child: photo),
      ),
      CoverStyle.polaroid => Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.md),
        child: Transform.rotate(
          angle: -0.0175,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.all(Radius.circular(4)),
                  boxShadow: [
                    BoxShadow(color: Color(0x261F2421), blurRadius: 12, offset: Offset(0, 4)),
                  ],
                ),
                child: Padding(padding: const EdgeInsets.all(6), child: photo),
              ),
              const Positioned(left: -16, top: 2, child: WashiTape(width: 56, angle: -0.66)),
              const Positioned(right: -16, top: 2, child: WashiTape(width: 56, angle: 0.66)),
            ],
          ),
        ),
      ),
    };
  }
}
