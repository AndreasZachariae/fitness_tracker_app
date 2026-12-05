import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/regions.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/skill_points.dart';
import '../../domain/robot/stats.dart';
import '../../widgets/info_button.dart';
import '../../widgets/tab_page.dart';
import 'robot_icon.dart';

/// Tab "Roboter" (2.0.0, docs/ROBOTER.md). Stage 2 shows the values the
/// robot is computed from as a plain list; the pixel robot, the battle
/// program and the battles follow in the next stages.
class RobotPage extends ConsumerWidget {
  const RobotPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final robot = ref.watch(robotStatusProvider);
    return TabPage(
      title: S.tabRobot,
      body: robot == null
          ? const SizedBox.shrink()
          : _RobotValues(robot: robot),
    );
  }
}

class _RobotValues extends StatelessWidget {
  const _RobotValues({required this.robot});

  final RobotStatus robot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            RobotIcon(
              filled: true,
              size: 48,
              color: robot.onEmergencyPower
                  ? theme.colorScheme.outline
                  : theme.colorScheme.primary,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                robot.window == null ? S.robotFirstTraining : S.robotPreview,
                style: muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (robot.uncategorized > 0) ...[
          _UncategorizedHint(count: robot.uncategorized),
          const SizedBox(height: 12),
        ],
        _RegionsCard(robot: robot),
        const SizedBox(height: 12),
        _ValuesCard(robot: robot),
      ],
    );
  }
}

class _RegionsCard extends StatelessWidget {
  const _RegionsCard({required this.robot});

  final RobotStatus robot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final window = robot.window;
    String day(DateTime d) => formatShortDate(d);
    final subtitle = window == null
        ? null
        : (robot.windowFrozen ? S.robotWindowFrozen : S.robotWindow)(
            day(window.from.toLocalDateTime()),
            day(window.to.toLocalDateTime()),
          );
    return Card(
      key: const ValueKey('robot-regions'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    S.robotRegions,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const InfoButton(
                  title: S.robotRegions,
                  text: S.robotRegionsInfo,
                ),
              ],
            ),
            if (subtitle != null) Text(subtitle, style: muted),
            const SizedBox(height: 4),
            for (final r in RobotRegion.values)
              _RegionRow(
                region: r,
                percent: robot.shares.percent(r),
                strength: robot.strengths[r]!,
                stage: robot.stages[r]!,
              ),
          ],
        ),
      ),
    );
  }
}

class _RegionRow extends StatelessWidget {
  const _RegionRow({
    required this.region,
    required this.percent,
    required this.strength,
    required this.stage,
  });

  final RobotRegion region;
  final int percent;
  final int strength;
  final int stage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      key: ValueKey('robot-region-${region.code}'),
      padding: const EdgeInsets.only(top: 8, right: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${S.category(region.category)} $percent %',
                  style: theme.textTheme.bodyLarge,
                ),
                Text(
                  '${S.robotAction(RobotAction.attackOf(region))} · '
                  '${S.robotStage(stage)}',
                  style: muted,
                ),
              ],
            ),
          ),
          Semantics(
            label: S.robotStrength(strength),
            child: ExcludeSemantics(child: _Pips(filled: strength, of: 4)),
          ),
        ],
      ),
    );
  }
}

/// ●●●○
class _Pips extends StatelessWidget {
  const _Pips({required this.filled, required this.of});

  final int filled;
  final int of;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < of; i++)
          Container(
            width: 10,
            height: 10,
            margin: const EdgeInsets.only(left: 4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < filled ? scheme.primary : null,
              border: Border.all(color: scheme.primary, width: 1.5),
            ),
          ),
      ],
    );
  }
}

class _ValuesCard extends StatelessWidget {
  const _ValuesCard({required this.robot});

  final RobotStatus robot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final emergency = robot.onEmergencyPower;
    String penalty(String value, String minus) =>
        emergency ? '$value (${S.robotEmergencyPenalty} −$minus)' : value;
    return Card(
      key: const ValueKey('robot-values'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(S.robotValues, style: theme.textTheme.titleMedium),
            ),
            _ValueRow(
              label: S.robotBattery,
              value: S.robotBatteryState(robot.battery),
              info: S.robotBatteryInfo,
            ),
            _ValueRow(
              label: S.robotStreak,
              value: '${robot.streak} ${S.streakWeeksLabel(robot.streak)}',
            ),
            _ValueRow(
              label: S.robotPrecision,
              value: penalty(
                formatPercent(robot.precision),
                formatPercent(emergencyPrecisionPenalty),
              ),
              info: S.robotPrecisionInfo,
            ),
            _ValueRow(
              label: S.robotTempo,
              value: S.robotTempoValue(robot.tempo),
              info: S.robotTempoInfo,
            ),
            _ValueRow(
              label: S.robotHitPoints,
              value: penalty('${robot.hitPoints}', '$emergencyHitPointPenalty'),
              info: S.robotHitPointsInfo,
            ),
            _ValueRow(
              label: S.robotLuck,
              value: formatPercent(robot.luck),
              info: S.robotLuckInfo,
            ),
            _ValueRow(
              label: S.robotSkillPoints,
              value: S.robotSkillPointsValue(
                availableSkillPoints(earned: robot.earnedSkillPoints, spent: 0),
              ),
              info: S.robotSkillPointsInfo,
              detail: S.robotSkillRecords(robot.skillRecords.length),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueRow extends StatelessWidget {
  const _ValueRow({
    required this.label,
    required this.value,
    this.info,
    this.detail,
  });

  final String label;
  final String value;
  final String? info;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: muted),
                  Text(value, style: theme.textTheme.bodyLarge),
                  if (detail != null) Text(detail!, style: muted),
                ],
              ),
            ),
          ),
          if (info != null)
            InfoButton(title: label, text: info!)
          else
            const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _UncategorizedHint extends StatelessWidget {
  const _UncategorizedHint({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('robot-uncategorized'),
      color: theme.colorScheme.surfaceContainerHighest,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.robotUncategorized(count)),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push(AppRoutes.exercises),
                child: const Text(S.robotToExercises),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
