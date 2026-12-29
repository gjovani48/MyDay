import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/sync/sync_controller.dart';
import '../data/auth_service.dart';
import 'account_providers.dart';

enum DeleteAccountResult {
  deleted,

  /// They backed out of Google's check; nothing was deleted.
  cancelled,

  /// They confirmed with another Google account; nothing was deleted.
  wrongAccount,

  /// Usually no connection. Whatever was deleted stays deleted; trying again
  /// finishes the job.
  failed,
}

final deleteAccountProvider = Provider<Future<DeleteAccountResult> Function()>(
  (ref) =>
      () => deleteAccount(ref),
);

/// Deletes the signed-in person's account and cloud backup. The pages on
/// this phone stay, and MyDay carries on without an account.
///
/// Order matters: Google confirms it's them first, so backing out deletes
/// nothing; backups are paused so no page is uploaded again mid-way; the
/// cloud copy goes before the account, as only the account may delete it.
Future<DeleteAccountResult> deleteAccount(Ref ref) async {
  final auth = ref.read(authServiceProvider);
  final cloud = ref.read(cloudStoreProvider);
  final sync = ref.read(syncServiceProvider);
  final account = ref.read(accountProvider).value;
  if (cloud == null || sync == null || account == null) return DeleteAccountResult.failed;

  try {
    switch (await auth.confirmIdentity()) {
      case IdentityCheck.cancelled:
        return DeleteAccountResult.cancelled;
      case IdentityCheck.wrongAccount:
        return DeleteAccountResult.wrongAccount;
      case IdentityCheck.confirmed:
        break;
    }
    return await ref.read(syncControllerProvider.notifier).withBackupsPaused(() async {
      await cloud.deleteAll(account.uid);
      await auth.deleteAccount();
      await sync.accountDeleted(account.uid);
      return DeleteAccountResult.deleted;
    });
  } catch (_) {
    // No details in logs: an error can carry account details.
    return DeleteAccountResult.failed;
  }
}
