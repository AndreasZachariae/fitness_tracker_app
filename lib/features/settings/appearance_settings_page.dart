import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_de.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../widgets/settings_section.dart';

/// Settings → Darstellung (1.2.1): the theme and, since 2.1.1, the view
/// of the running training.
class AppearanceSettingsPage extends ConsumerWidget {
  const AppearanceSettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider).value;
    final update = settingsUpdater(context, ref);
    return Scaffold(
      appBar: AppBar(title: const Text(S.sectionAppearance)),
      body: settings == null
          ? const SizedBox.shrink()
          : ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                const SettingsSectionHeader(S.sectionTheme, first: true),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SegmentedButton<ThemePreference>(
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(
                        value: ThemePreference.system,
                        label: Text(S.themeSystem),
                      ),
                      ButtonSegment(
                        value: ThemePreference.light,
                        label: Text(S.themeLight),
                      ),
                      ButtonSegment(
                        value: ThemePreference.dark,
                        label: Text(S.themeDark),
                      ),
                    ],
                    selected: {settings.themeMode},
                    onSelectionChanged: (v) =>
                        update((s) => s.copyWith(themeMode: v.single)),
                  ),
                ),
                // 1.7.0: a second view for a phone in a device mount (here
                // since 2.1.1, before under Training).
                const SettingsSectionHeader(S.sectionTrainingLayout),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                  child: SegmentedButton<TrainingLayout>(
                    key: const ValueKey('training-layout'),
                    segments: [
                      for (final l in TrainingLayout.values)
                        ButtonSegment(
                          value: l,
                          label: Text(S.trainingLayout(l)),
                        ),
                    ],
                    selected: {settings.trainingLayout},
                    showSelectedIcon: false,
                    onSelectionChanged: (v) =>
                        update((s) => s.copyWith(trainingLayout: v.first)),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Text(
                    S.trainingLayoutHint(settings.trainingLayout),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
    );
  }
}
