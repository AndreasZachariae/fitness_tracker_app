import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/l10n/strings_de.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/period.dart';
import '../../domain/statistics.dart';
import '../../widgets/charts.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/tab_page.dart';
import '../history/history_tab.dart';
import 'exercise_stats_tab.dart';
import 'overall_stats_tab.dart';
import 'records_tab.dart';

/// Tab "Statistik" (SPEC §6.5).
class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage>
    with SingleTickerProviderStateMixin {
  /// Index of "Verlauf" (2.0.0), the last tab.
  static const _historyTab = 3;

  late final _tabs = TabController(length: 4, vsync: this)
    ..addListener(_tabChanged);
  bool _onHistory = false;
  StatsPeriod _period = StatsPeriod.threeMonths;
  int? _exerciseId;
  final _metrics = <int, ExerciseMetric>{};

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  /// The period does not apply to the history list: hide its selector there.
  void _tabChanged() {
    final onHistory = _tabs.index == _historyTab;
    if (onHistory != _onHistory) setState(() => _onHistory = onHistory);
  }

  void _openExercise(int exerciseId) {
    setState(() => _exerciseId = exerciseId);
    _tabs.animateTo(1);
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(statsDataProvider).value;
    final today = LocalDate.fromDateTime(ref.watch(clockProvider).now());
    // Sessions whose exercises were all removed are in the history but not
    // in the statistics: the history must stay reachable then (2.0.0).
    final hasHistory = ref.watch(historyProvider).value?.isNotEmpty ?? false;
    final noStats = data != null && data.trainings.isEmpty;
    const empty = EmptyState(icon: Icons.insights, message: S.statsNoData);
    return TabPage(
      title: S.tabStats,
      body: data == null
          ? const SizedBox.shrink()
          : noStats && !hasHistory
          ? empty
          : Column(
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  child: _onHistory || noStats
                      ? const SizedBox(width: double.infinity)
                      : Padding(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                          child: SizedBox(
                            width: double.infinity,
                            child: PeriodSelector(
                              value: _period,
                              onChanged: (p) => setState(() => _period = p),
                            ),
                          ),
                        ),
                ),
                // Four short tabs (2.0.0: + "Verlauf"); beyond 150 % they
                // would be cut (M10). Less padding so they fit at 150 %.
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.5,
                  child: TabBar(
                    controller: _tabs,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    // 1.5.1: "Gesamt" first and the start page.
                    tabs: const [
                      Tab(text: S.statsTabOverall),
                      Tab(text: S.statsTabExercise),
                      Tab(text: S.statsTabRecords),
                      Tab(text: S.statsTabHistory),
                    ],
                  ),
                ),
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      if (noStats) ...[
                        empty,
                        empty,
                        empty,
                      ] else ...[
                        OverallStatsTab(
                          data: data,
                          period: _period,
                          today: today,
                        ),
                        ExerciseStatsTab(
                          data: data,
                          period: _period,
                          today: today,
                          exerciseId: _exerciseId,
                          metrics: _metrics,
                          onExercise: (id) => setState(() => _exerciseId = id),
                          onMetric: (id, m) => setState(() => _metrics[id] = m),
                        ),
                        RecordsTab(data: data, onTap: _openExercise),
                      ],
                      const HistoryTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
