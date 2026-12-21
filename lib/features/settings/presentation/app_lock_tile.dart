import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../application/app_lock.dart';
import '../data/device_lock.dart';

/// The App lock switch on Profile. The phone checks it's its owner before
/// the lock goes on or off.
class AppLockTile extends ConsumerStatefulWidget {
  const AppLockTile({super.key});

  @override
  ConsumerState<AppLockTile> createState() => _AppLockTileState();
}

class _AppLockTileState extends ConsumerState<AppLockTile> {
  var _busy = false;

  Future<void> _set(bool on) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    final result = await ref
        .read(appLockProvider.notifier)
        .setEnabled(on: on, reason: on ? l10n.appLockTurnOnReason : l10n.appLockTurnOffReason);
    if (!mounted) return;
    setState(() => _busy = false);
    final problem = switch (result) {
      UnlockResult.notSetUp => l10n.appLockNotSetUp,
      UnlockResult.lockedOut => l10n.appLockLockedOut,
      UnlockResult.failed => l10n.appLockFailed,
      UnlockResult.unlocked || UnlockResult.cancelled => null,
    };
    if (problem != null) messenger.showSnackBar(SnackBar(content: Text(problem)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SwitchListTile(
      value: ref.watch(appLockEnabledProvider).value ?? false,
      onChanged: _busy ? null : _set,
      secondary: const Icon(Icons.lock_outline_rounded),
      title: Text(l10n.appLockSetting),
      subtitle: Text(l10n.appLockSettingHelp),
    );
  }
}
