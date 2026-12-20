import '../../../../l10n/l10n.dart';
import '../../../entries/data/entry_style.dart';

/// Names for colours and papers, for screen readers and labels.
String swatchLabel(AppLocalizations l10n, String id) => switch (id) {
  'ink' => l10n.swatchInk,
  'brick' => l10n.swatchBrick,
  'navy' => l10n.swatchNavy,
  'forest' => l10n.swatchForest,
  'plum' => l10n.swatchPlum,
  'brown' => l10n.swatchBrown,
  'cream' => l10n.swatchCream,
  'butter' => l10n.swatchButter,
  'blush' => l10n.swatchBlush,
  'mint' => l10n.swatchMint,
  'sky' => l10n.swatchSky,
  'lavender' => l10n.swatchLavender,
  'night' => l10n.swatchNight,
  'wine' => l10n.swatchWine,
  'sunset' => l10n.swatchSunset,
  'dawn' => l10n.swatchDawn,
  'meadow' => l10n.swatchMeadow,
  'ocean' => l10n.swatchOcean,
  'lilac' => l10n.swatchLilac,
  'midnight' => l10n.swatchMidnight,
  'lined' => l10n.paperLined,
  'dotted' => l10n.paperDotted,
  'grid' => l10n.paperGrid,
  'kraft' => l10n.paperKraft,
  _ => id,
};

String coverStyleLabel(AppLocalizations l10n, CoverStyle style) => switch (style) {
  CoverStyle.full => l10n.coverFull,
  CoverStyle.rounded => l10n.coverRounded,
  CoverStyle.polaroid => l10n.coverPolaroid,
};
