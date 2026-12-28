import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/crash/crash_reports.dart';
import '../../../l10n/l10n.dart';

/// The Send crash reports switch on Profile.
class CrashReportsTile extends ConsumerWidget {
  const CrashReportsTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    return SwitchListTile(
      value: ref.watch(crashReportsEnabledProvider).value ?? true,
      onChanged: ref.read(crashReportsActionsProvider),
      secondary: const Icon(Icons.bug_report_outlined),
      title: Text(l10n.crashReportsSetting),
      subtitle: Text(l10n.crashReportsSettingHelp),
    );
  }
}
