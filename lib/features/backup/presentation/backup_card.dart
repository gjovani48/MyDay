import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../l10n/l10n.dart';
import '../application/backup_providers.dart';
import '../data/backup_service.dart';

/// Export and Import backup file, on the Profile screen.
class BackupCard extends ConsumerStatefulWidget {
  const BackupCard({super.key});

  @override
  ConsumerState<BackupCard> createState() => _BackupCardState();
}

enum _Job { export, import }

class _BackupCardState extends ConsumerState<BackupCard> {
  _Job? _busy;
  final _exportKey = GlobalKey();

  Future<void> _run(_Job job, Future<String?> Function() work) async {
    if (_busy != null) return;
    setState(() => _busy = job);
    final messenger = ScaffoldMessenger.of(context);
    String? message;
    try {
      message = await work();
    } on BackupFormatException {
      message = mounted ? context.l10n.backupNotMyDay : null;
    } catch (_) {
      if (mounted) {
        message = job == _Job.export
            ? context.l10n.backupExportFailed
            : context.l10n.backupImportFailed;
      }
    } finally {
      if (mounted) setState(() => _busy = null);
    }
    if (message != null) messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<String?> _export() async {
    final l10n = context.l10n;
    final box = _exportKey.currentContext?.findRenderObject() as RenderBox?;
    final origin = box == null ? null : box.localToGlobal(Offset.zero) & box.size;
    final file = await ref.read(backupServiceProvider).export();
    await ref.read(backupFilesProvider).share(file, origin: origin);
    return file.existsSync() ? null : l10n.backupExportFailed;
  }

  Future<String?> _import() async {
    final l10n = context.l10n;
    final service = ref.read(backupServiceProvider);
    final path = await ref.read(backupFilesProvider).pick();
    if (path == null || !mounted) return null;
    final summary = await service.inspect(path);
    if (!mounted) return null;
    // No spinner while the user reads the question; the dialog blocks taps.
    setState(() => _busy = null);
    final date = DateFormat.yMMMMd(Localizations.localeOf(context).toString());
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupImportTitle),
        content: Text(l10n.backupImportBody(summary.entries, date.format(summary.exportedAt))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.backupImportConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return null;
    setState(() => _busy = _Job.import);
    final result = await service.import(path);
    if (result.added + result.updated == 0) return l10n.backupImportNothingNew;
    return l10n.backupImported(result.added, result.updated).trim();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    Widget trailing(_Job job) => _busy == job
        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
        : const Icon(Icons.chevron_right_rounded);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          ListTile(
            key: _exportKey,
            minTileHeight: 64,
            leading: const Icon(Icons.ios_share_rounded),
            title: Text(l10n.backupExport),
            subtitle: Text(l10n.backupExportHelp),
            trailing: trailing(_Job.export),
            enabled: _busy == null,
            onTap: () => _run(_Job.export, _export),
          ),
          Divider(height: 1, color: context.colors.line),
          ListTile(
            minTileHeight: 64,
            leading: const Icon(Icons.download_rounded),
            title: Text(l10n.backupImport),
            subtitle: Text(l10n.backupImportHelp),
            trailing: trailing(_Job.import),
            enabled: _busy == null,
            onTap: () => _run(_Job.import, _import),
          ),
        ],
      ),
    );
  }
}
