import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../entries/application/entries_providers.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/data/settings_repository.dart';

/// The coach marks, in the order they can appear.
enum Tip {
  /// On Home, over the New page button, until the first page.
  newPage,

  /// In the editor: the Aa (font and ink) button.
  font,

  /// In the editor, after the first save: the Saved tick.
  saved,

  /// In the editor, once there is something to share: the share button.
  share,
}

/// Which tips were seen, and whether the person chose "Skip tips".
class TipsState {
  const TipsState({this.seen = const {}, this.off = false});

  final Set<Tip> seen;
  final bool off;

  bool shouldShow(Tip tip) => !off && !seen.contains(tip);

  static TipsState parse(String? text) {
    if (text == null) return const TipsState();
    try {
      final json = (jsonDecode(text) as Map).cast<String, dynamic>();
      final names = Tip.values.asNameMap();
      return TipsState(
        seen: {for (final n in json['seen'] as List? ?? const []) ?names[n]},
        off: json['off'] == true,
      );
    } catch (_) {
      return const TipsState();
    }
  }

  String encode() => jsonEncode({
    'seen': [for (final t in seen) t.name],
    'off': off,
  });
}

/// False in tests, so tips don't cover the screen; tests about tips turn it
/// on.
final coachMarksEnabledProvider = Provider<bool>((ref) => true);

final tipsProvider = StreamProvider<TipsState>(
  (ref) =>
      ref.watch(settingsRepositoryProvider).watch(SettingsRepository.tipsKey).map(TipsState.parse),
);

/// Saving which tips were seen.
class Tips {
  Tips(this._settings);

  final SettingsRepository _settings;

  Future<TipsState> _current() async =>
      TipsState.parse(await _settings.get(SettingsRepository.tipsKey));

  Future<void> _save(TipsState state) => _settings.set(SettingsRepository.tipsKey, state.encode());

  /// "Got it": this tip won't show again.
  Future<void> markSeen(Tip tip) async {
    final now = await _current();
    await _save(TipsState(seen: {...now.seen, tip}, off: now.off));
  }

  /// "Skip tips": no more tips.
  Future<void> skipAll() async {
    final now = await _current();
    await _save(TipsState(seen: now.seen, off: true));
  }

  /// Plays every tip again (Replay welcome tour).
  Future<void> reset() => _save(const TipsState());
}

final tipsActionsProvider = Provider<Tips>((ref) => Tips(ref.watch(settingsRepositoryProvider)));

/// True when Home should point at the New page button: tips are on, this one
/// wasn't seen, and the diary has no pages yet.
final homeTipReadyProvider = Provider.autoDispose<bool>((ref) {
  if (!ref.watch(coachMarksEnabledProvider)) return false;
  final tips = ref.watch(tipsProvider).value;
  final recent = ref.watch(recentEntriesProvider).value;
  return tips != null && recent != null && recent.isEmpty && tips.shouldShow(Tip.newPage);
});
