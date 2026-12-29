import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/application/settings_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../data/entry_style.dart';

/// The style saved with "Save as my default style", or null for MyDay's own.
/// New blank pages start with it; templates keep their own.
final savedDefaultStyleProvider = StreamProvider<EntryStyle?>(
  (ref) =>
      ref.watch(settingsRepositoryProvider).watch(SettingsRepository.defaultStyleKey).map(_parse),
);

/// The style a new blank page starts with, read once.
Future<EntryStyle> readDefaultStyle(SettingsRepository settings) async =>
    _parse(await settings.get(SettingsRepository.defaultStyleKey)) ?? const EntryStyle();

/// Saves the parts of [style] that suit any page (see [EntryStyle.asDefault]).
Future<void> saveDefaultStyle(SettingsRepository settings, EntryStyle style) =>
    settings.set(SettingsRepository.defaultStyleKey, defaultStyleJson(style));

/// Back to MyDay's own style.
Future<void> resetDefaultStyle(SettingsRepository settings) =>
    settings.remove(SettingsRepository.defaultStyleKey);

/// What [saveDefaultStyle] would store for [style], to tell whether a page
/// already has the saved default.
String defaultStyleJson(EntryStyle style) => jsonEncode(style.asDefault().toJson());

EntryStyle? _parse(String? json) {
  if (json == null) return null;
  try {
    return EntryStyle.fromJson((jsonDecode(json) as Map).cast<String, dynamic>());
  } catch (_) {
    // A damaged setting falls back to MyDay's style instead of failing.
    return null;
  }
}
