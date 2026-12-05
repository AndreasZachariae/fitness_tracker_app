import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/clock.dart';
import '../../core/format/formatters.dart';
import '../../core/l10n/strings_de.dart';
import '../../core/router.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/actions.dart';
import '../../domain/robot/loadout.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/regions.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/skill_points.dart';
import '../../domain/robot/speech.dart';
import '../../domain/robot/stats.dart';
import '../../widgets/info_button.dart';
import '../../widgets/name_dialog.dart';
import '../../widgets/tab_page.dart';
import 'modules_section.dart';
import 'program_editor.dart';
import 'robot_fight.dart';
import 'robot_stage.dart';

/// Tab "Roboter" (2.0.0, docs/ROBOTER.md §7): speech bubble, the pixel
/// robot with its regions, battery and values. Battle program, modules and
/// battles follow in the next stages.
class RobotPage extends ConsumerWidget {
  const RobotPage({super.key});

  Future<void> _rename(BuildContext context, WidgetRef ref, String name) =>
      showNameDialog(
        context,
        title: S.robotNameTitle,
        confirmLabel: S.save,
        initialValue: name,
        onSubmit: (value) async =>
            await ref.read(robotRepositoryProvider).rename(value)
            ? null
            : S.robotNameTooLong,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final robot = ref.watch(robotStatusProvider);
    final state = ref.watch(robotStateProvider).value;
    final loadout = ref.watch(loadoutProvider);
    final today = LocalDate.fromDateTime(ref.watch(clockProvider).now());
    final repo = ref.read(robotRepositoryProvider);
    return TabPage(
      title: state?.name ?? S.tabRobot,
      actions: [
        if (state != null)
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: S.robotRename,
            onPressed: () => _rename(context, ref, state.name),
          ),
      ],
      body: robot == null || state == null || loadout == null
          ? const SizedBox.shrink()
          : _RobotView(
              robot: robot,
              state: state,
              loadout: loadout,
              today: today,
              onName: () => _rename(context, ref, state.name),
              onProgram: repo.setProgram,
              onUnlock: (m) => repo.unlock(m, loadout.availablePoints),
              onEquip: repo.setPassiveModule,
              onPaint: repo.setPaint,
              onFight: () => showFightSheet(context, ref),
              onLog: () => context.go(AppRoutes.battleLog),
            ),
    );
  }
}

class _RobotView extends StatelessWidget {
  const _RobotView({
    required this.robot,
    required this.state,
    required this.loadout,
    required this.today,
    required this.onName,
    required this.onProgram,
    required this.onUnlock,
    required this.onEquip,
    required this.onPaint,
    required this.onFight,
    required this.onLog,
  });

  final RobotStatus robot;
  final RobotState state;
  final Loadout loadout;
  final LocalDate today;
  final VoidCallback onName;
  final ValueChanged<List<RobotAction?>?> onProgram;
  final ValueChanged<RobotModule> onUnlock;
  final void Function(RobotModule module, bool equipped) onEquip;
  final ValueChanged<PaintJob> onPaint;
  final VoidCallback onFight;
  final VoidCallback onLog;

  void _showRegion(BuildContext context, RobotRegion region) {
    final action = RobotAction.attackOf(region);
    final strength = robot.strengths[region]!;
    final name = S.category(region.category);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final theme = Theme.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.robotRegionSheetTitle(name, S.robotAction(action)),
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    StrengthPips(strength: strength, size: 12),
                    const SizedBox(width: 12),
                    Text(
                      S.robotAttackValue(action, action.baseValue(strength)!),
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(S.robotActionEffect(action)),
                const SizedBox(height: 8),
                Text(
                  S.robotRegionSheetBody(
                    robot.shares.percent(region),
                    strength,
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final occasion = speechOccasion(robot, today);
    final lines = S.robotSpeech(occasion);
    final window = robot.window;
    String day(LocalDate d) => formatShortDate(d.toLocalDateTime());
    return ListView(
      key: const ValueKey('robot-list'),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        _SpeechBubble(text: lines[speechLine(today, lines.length)]),
        const SizedBox(height: 12),
        if (!state.named) ...[
          _NamePrompt(onName: onName),
          const SizedBox(height: 12),
        ],
        RobotStage(
          robot: robot,
          paint: state.paint ?? PaintJob.bestFor(robot.totalTrainings),
          record: occasion == SpeechOccasion.record,
          onRegion: (r) => _showRegion(context, r),
        ),
        const SizedBox(height: 12),
        _BatteryRow(robot: robot),
        Row(
          children: [
            Expanded(
              child: Text(
                window == null
                    ? S.robotFirstTraining
                    : (robot.windowFrozen
                          ? S.robotWindowFrozen
                          : S.robotWindow)(day(window.from), day(window.to)),
                style: muted,
              ),
            ),
            const InfoButton(title: S.robotRegions, text: S.robotRegionsInfo),
          ],
        ),
        if (robot.uncategorized > 0) ...[
          const SizedBox(height: 8),
          _UncategorizedHint(count: robot.uncategorized),
        ],
        const SizedBox(height: 12),
        FilledButton.icon(
          key: const ValueKey('robot-fight'),
          icon: const Icon(Icons.sports_kabaddi),
          label: const Text(S.robotFight),
          onPressed: onFight,
        ),
        TextButton(
          key: const ValueKey('robot-log'),
          onPressed: onLog,
          child: const Text(S.robotBattleLog),
        ),
        const SizedBox(height: 4),
        _ValuesCard(robot: robot, loadout: loadout, builtAt: state.builtAt),
        const SizedBox(height: 12),
        ProgramEditor(
          loadout: loadout,
          onChanged: onProgram,
          onReset: () => onProgram(null),
        ),
        const SizedBox(height: 12),
        ModulesSection(loadout: loadout, onUnlock: onUnlock, onEquip: onEquip),
        const SizedBox(height: 12),
        PaintSection(
          selected: state.paint ?? PaintJob.bestFor(robot.totalTrainings),
          trainings: robot.totalTrainings,
          onSelect: onPaint,
        ),
        const SizedBox(height: 12),
        Text(S.robotPreview, style: muted, textAlign: TextAlign.center),
      ],
    );
  }
}

class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.surfaceContainerHighest;
    return Column(
      children: [
        Container(
          key: const ValueKey('robot-speech'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
        ),
        CustomPaint(size: const Size(16, 8), painter: _TailPainter(color)),
      ],
    );
  }
}

class _TailPainter extends CustomPainter {
  _TailPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_TailPainter old) => old.color != color;
}

class _BatteryRow extends StatelessWidget {
  const _BatteryRow({required this.robot});

  final RobotStatus robot;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final (icon, color) = switch (robot.battery) {
      Battery.full => (Icons.battery_full, scheme.primary),
      Battery.half || Battery.fresh => (Icons.battery_4_bar, scheme.onSurface),
      Battery.charging => (Icons.battery_charging_full, scheme.onSurface),
      Battery.low => (Icons.battery_alert, scheme.error),
      Battery.emergency => (Icons.battery_0_bar, scheme.error),
    };
    return Row(
      key: const ValueKey('robot-battery'),
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                S.robotBatteryState(robot.battery),
                style: theme.textTheme.bodyLarge,
              ),
              Text(
                '${S.robotStreak}: ${robot.streak} '
                '${S.streakWeeksLabel(robot.streak)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const InfoButton(title: S.robotBattery, text: S.robotBatteryInfo),
      ],
    );
  }
}

class _ValuesCard extends StatelessWidget {
  const _ValuesCard({
    required this.robot,
    required this.loadout,
    required this.builtAt,
  });

  final RobotStatus robot;
  final Loadout loadout;
  final DateTime builtAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final emergency = robot.onEmergencyPower;
    String with_(String value, List<String> notes) =>
        notes.isEmpty ? value : '$value (${notes.join(', ')})';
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
              label: S.robotPrecision,
              value: with_(formatPercent(loadout.precision), [
                if (emergency)
                  '${S.robotEmergencyPenalty} −'
                      '${formatPercent(emergencyPrecisionPenalty)}',
                if (loadout.has(RobotModule.targetSensor))
                  S.robotModuleBonus(S.robotModule(RobotModule.targetSensor)),
              ]),
              info: S.robotPrecisionInfo,
            ),
            _ValueRow(
              label: S.robotTempo,
              value: S.robotTempoValue(loadout.tempo),
              info: S.robotTempoInfo,
            ),
            _ValueRow(
              label: S.robotHitPoints,
              value: with_('${loadout.hitPoints}', [
                if (emergency)
                  '${S.robotEmergencyPenalty} −$emergencyHitPointPenalty',
                if (loadout.has(RobotModule.extraBattery))
                  S.robotModuleBonus(S.robotModule(RobotModule.extraBattery)),
              ]),
              info: S.robotHitPointsInfo,
            ),
            _ValueRow(
              label: S.robotLuck,
              value: formatPercent(loadout.luck),
              info: S.robotLuckInfo,
            ),
            _ValueRow(
              label: S.robotSkillPoints,
              value: S.robotSkillPointsValue(loadout.availablePoints),
              info: S.robotSkillPointsInfo,
              detail: S.robotSkillEarned(
                startSkillPoints,
                robot.earnedSkillPoints,
                formatShortDate(builtAt),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NamePrompt extends StatelessWidget {
  const _NamePrompt({required this.onName});

  final VoidCallback onName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      key: const ValueKey('robot-name-prompt'),
      color: theme.colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              S.robotNameTitle,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              S.robotNamePrompt,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: onName,
                child: const Text(S.robotNameButton),
              ),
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
