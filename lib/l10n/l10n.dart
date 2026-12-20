import 'package:flutter/widgets.dart';

import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

extension L10nContext on BuildContext {
  /// The app's translated strings, e.g. `context.l10n.newEntry`.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
