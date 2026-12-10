import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/format/formatters.dart';
import '../../../core/l10n/strings_de.dart';
import '../../../core/platform.dart';
import '../../../data/providers.dart';
import '../../../widgets/settings_section.dart';
import 'data_actions.dart';

/// Settings → Daten (1.2.1): backup, restore, export. Since 2.1.1 the app
/// makes a backup by itself every two weeks; no reminder any more.
class DataSettingsPage extends ConsumerWidget {
  const DataSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    final sessionRunning = ref.watch(activeSessionProvider).value != null;
    // Web app (2.2.0): no Download folder; backups go through the share
    // sheet, a hint reminds after 14 days.
    final folder = ref.watch(platformFeaturesProvider).backupFolder;
    return Scaffold(
      appBar: AppBar(title: const Text(S.sectionData)),
      body: settings == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                const SettingsSectionHeader(S.sectionBackup, first: true),
                ListTile(
                  leading: const Icon(Icons.backup_outlined),
                  title: const Text(S.createBackup),
                  // 1.6.1: straight into Download/GymLog.
                  subtitle: Text(
                    '${folder ? S.backupAuto : S.backupWeb}\n'
                    '${settings.lastBackupAt == null ? S.noBackupYet : S.lastBackup(formatDateTime(settings.lastBackupAt!))}',
                  ),
                  isThreeLine: true,
                  onTap: () => createBackupFlow(context, ref),
                ),
                if (folder)
                  ListTile(
                    key: const ValueKey('backup-elsewhere'),
                    leading: const Icon(Icons.share_outlined),
                    title: const Text(S.backupElsewhere),
                    onTap: () => createBackupElsewhereFlow(context, ref),
                  ),
                ListTile(
                  enabled: !sessionRunning,
                  leading: const Icon(Icons.settings_backup_restore),
                  title: const Text(S.restoreBackup),
                  subtitle: sessionRunning
                      ? const Text(S.restoreBlocked)
                      : null,
                  onTap: () => restoreBackupFlow(context, ref),
                ),
                const SettingsSectionHeader(S.sectionExport),
                ListTile(
                  leading: const Icon(Icons.table_view_outlined),
                  title: const Text(S.exportCsv),
                  subtitle: const Text(S.exportCsvSubtitle),
                  onTap: () => exportCsvFlow(context, ref),
                ),
              ],
            ),
    );
  }
}
