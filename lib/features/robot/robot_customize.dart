import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/strings_de.dart';
import '../../data/providers.dart';
import '../../domain/models/models.dart';
import '../../domain/robot/paint_jobs.dart';
import '../../domain/robot/robot.dart';
import '../../domain/robot/stats.dart';
import '../../widgets/snackbars.dart';
import 'robot_stage.dart';
import 'sprites/robot_painter.dart';
import 'sprites/robot_sprite.dart';

/// "Roboter anpassen" (2.0.0, the wrench on the robot tab): name and paint
/// job.
class CustomizePage extends ConsumerWidget {
  const CustomizePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final robot = ref.watch(robotStatusProvider);
    final state = ref.watch(robotStateProvider).value;
    return Scaffold(
      appBar: AppBar(title: const Text(S.robotCustomize)),
      body: robot == null || state == null
          ? const SizedBox.shrink()
          : _CustomizeView(robot: robot, state: state),
    );
  }
}

class _CustomizeView extends ConsumerStatefulWidget {
  const _CustomizeView({required this.robot, required this.state});

  final RobotStatus robot;
  final RobotState state;

  @override
  ConsumerState<_CustomizeView> createState() => _CustomizeViewState();
}

class _CustomizeViewState extends ConsumerState<_CustomizeView> {
  static const _fieldHeight = 56.0;

  late final _name = TextEditingController(
    text: widget.state.named ? widget.state.name : '',
  );
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final ok = await ref.read(robotRepositoryProvider).rename(_name.text);
    if (!mounted) return;
    setState(() => _error = ok ? null : S.robotNameInvalid);
    if (ok) {
      FocusScope.of(context).unfocus();
      showMessage(context, S.robotNameSaved);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final robot = widget.robot;
    final trainings = robot.totalTrainings;
    final selected = widget.state.paint ?? PaintJob.bestFor(trainings);
    final battery = robot.battery;
    final look = RobotLook(
      stages: robot.stages,
      mood: moodFor(battery.phase),
      rust: rustFor(battery.phase),
      powered: battery.phase != Battery.rusted,
    );
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final unit = ((140 / spriteWidth) * ratio).floorToDouble() / ratio;
    return ListView(
      key: const ValueKey('customize-list'),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Center(
          child: SizedBox(
            width: spriteWidth * unit,
            height: spriteHeight * unit,
            child: CustomPaint(
              key: const ValueKey('customize-preview'),
              painter: RolePainter(
                composeRobot(look),
                RobotColors.of(
                  selected,
                  level: battery.level,
                  phase: battery.phase,
                ),
                rim: theme.brightness == Brightness.dark
                    ? RobotColors.darkRim
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(S.robotName, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                key: const ValueKey('customize-name'),
                controller: _name,
                maxLength: RobotState.maxNameLength,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => _save(),
                decoration: InputDecoration(
                  hintText: widget.state.name,
                  errorText: _error,
                  border: const OutlineInputBorder(),
                  constraints: const BoxConstraints(minHeight: _fieldHeight),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // As tall as the field, top to top (the counter sits below).
            SizedBox(
              height: _fieldHeight,
              child: FilledButton(
                key: const ValueKey('customize-save'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, _fieldHeight),
                ),
                onPressed: _save,
                child: const Text(S.robotSave),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(S.robotPaint, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in PaintJob.values)
              ChoiceChip(
                key: ValueKey('robot-paint-${p.code}'),
                avatar: CircleAvatar(backgroundColor: RobotColors.of(p).body),
                label: Text(
                  p.unlockedWith(trainings)
                      ? S.robotPaintName(p)
                      : '${S.robotPaintName(p)} · '
                            '${S.robotPaintFrom(p.trainings)}',
                ),
                selected: p == selected,
                onSelected: p.unlockedWith(trainings)
                    ? (_) => ref.read(robotRepositoryProvider).setPaint(p)
                    : null,
              ),
          ],
        ),
      ],
    );
  }
}
