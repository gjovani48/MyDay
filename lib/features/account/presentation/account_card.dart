import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/routes.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/sync/sync_controller.dart';
import '../../../l10n/l10n.dart';
import '../application/account_providers.dart';
import '../data/auth_service.dart';

/// Sign in, or the account with its cloud backup, on the Profile screen.
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final account = ref.watch(accountProvider).value;
    return account == null ? const _SignedOut() : _SignedIn(account);
  }
}

class _SignedOut extends StatelessWidget {
  const _SignedOut();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Space.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.accountSignedOutTitle, style: context.text.titleMedium),
            const SizedBox(height: Space.xs),
            Text(l10n.accountSignedOutBody, style: context.text.bodyMedium),
            const SizedBox(height: Space.lg),
            FilledButton(
              onPressed: () => context.push(Routes.signIn),
              child: Text(l10n.accountSignIn),
            ),
          ],
        ),
      ),
    );
  }
}

class _SignedIn extends ConsumerWidget {
  const _SignedIn(this.account);

  final Account account;

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutTitle),
        content: Text(l10n.signOutBody),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.signOut)),
        ],
      ),
    );
    if (confirmed == true) await ref.read(authServiceProvider).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final phase = ref.watch(syncControllerProvider);
    final lastBackup = ref.watch(profileProvider).value?.lastBackupAt;
    final auto = ref.watch(autoBackupProvider).value ?? true;
    final name = account.displayName?.trim() ?? '';

    final status = switch (phase) {
      SyncPhase.running => l10n.cloudBackupRunning,
      SyncPhase.failed => l10n.cloudBackupFailed,
      SyncPhase.idle when lastBackup != null => l10n.cloudBackupDone(_when(context, lastBackup)),
      SyncPhase.idle => l10n.cloudBackupNever,
    };

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            minTileHeight: 72,
            leading: _Initial(name),
            title: Text(name.isEmpty ? l10n.accountNoName : name),
            subtitle: Text(
              account.provider == 'google.com' ? l10n.accountWithGoogle : l10n.accountNoName,
            ),
          ),
          Divider(height: 1, color: context.colors.line),
          ListTile(
            minTileHeight: 64,
            leading: Icon(
              phase == SyncPhase.failed ? Icons.cloud_off_rounded : Icons.cloud_done_outlined,
              color: phase == SyncPhase.failed ? context.colors.alert : null,
            ),
            title: Text(l10n.cloudBackupNow),
            subtitle: Text('$status\n${l10n.cloudBackupNoPhotos}'),
            isThreeLine: true,
            trailing: phase == SyncPhase.running
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : null,
            enabled: phase != SyncPhase.running,
            onTap: () => ref.read(syncControllerProvider.notifier).backUpNow(),
          ),
          Divider(height: 1, color: context.colors.line),
          SwitchListTile(
            value: auto,
            onChanged: (on) => setAutoBackup(ref, on: on),
            secondary: const Icon(Icons.sync_rounded),
            title: Text(l10n.cloudBackupAuto),
            subtitle: Text(l10n.cloudBackupAutoHelp),
          ),
          Divider(height: 1, color: context.colors.line),
          ListTile(
            minTileHeight: 56,
            leading: const Icon(Icons.logout_rounded),
            title: Text(l10n.signOut),
            onTap: () => _signOut(context, ref),
          ),
        ],
      ),
    );
  }

  static String _when(BuildContext context, DateTime time) {
    final locale = Localizations.localeOf(context).toString();
    return DateFormat.MMMd(locale).add_jm().format(time);
  }
}

/// The first letter of the name on sage. No photo is downloaded.
class _Initial extends StatelessWidget {
  const _Initial(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CircleAvatar(
      radius: 22,
      backgroundColor: context.colors.sageTint,
      foregroundColor: context.colors.sage,
      child: name.isEmpty
          ? const Icon(Icons.person_rounded)
          : Text(
              name.characters.first.toUpperCase(),
              style: context.text.titleMedium?.copyWith(color: context.colors.sage),
            ),
    ),
  );
}
