import 'package:flutter/material.dart';

import '../../core/l10n/strings_de.dart';
import '../../domain/robot/stat_symbol.dart';
import 'robot_details.dart';
import 'robot_icons.dart';

/// Where a module of a choice list is now.
sealed class ChoiceState {
  const ChoiceState();
}

/// In the slot being chosen for.
final class ChoiceHere extends ChoiceState {
  const ChoiceHere();
}

/// Not in use.
final class ChoiceFree extends ChoiceState {
  const ChoiceFree();
}

/// In another place ([place] counts from 1): greyed out and locked.
final class ChoiceUsed extends ChoiceState {
  const ChoiceUsed(this.place);

  final int place;
}

/// One module in a choice list (fourteenth and fifteenth phone tests: the
/// same for combat modules and upgrades): symbol, name and effects; the
/// state as a small tag on the right ("Hier", "Frei", locked "Platz n");
/// all cards equally high; one in use elsewhere grey and faded.
class ModuleChoiceCard extends StatelessWidget {
  const ModuleChoiceCard({
    required this.icon,
    required this.name,
    required this.effects,
    required this.state,
    required this.palette,
    required this.statusKey,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String name;
  final List<EffectLine> effects;
  final ChoiceState state;

  /// Green for combat modules, orange for upgrades.
  final ModulePalette palette;

  /// Key of the tag (tests).
  final Key statusKey;
  final VoidCallback? onTap;

  /// Room for the name and two lines of effects.
  static const height = 76.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: scheme.onSurfaceVariant,
    );
    final selected = state is ChoiceHere;
    final used = state is ChoiceUsed;
    final (status, tagIcon, fill, ink) = switch (state) {
      ChoiceHere() => (
        S.robotModHere,
        Icons.check,
        palette.accent,
        palette.background,
      ),
      ChoiceUsed(:final place) => (
        S.robotModUsedAt(place),
        Icons.lock_outline,
        scheme.surfaceContainerHighest,
        scheme.onSurfaceVariant,
      ),
      ChoiceFree() => (
        S.robotModFree,
        null,
        Colors.transparent,
        palette.accent,
      ),
    };
    final tag = Container(
      key: statusKey,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(12),
        border: state is ChoiceFree ? Border.all(color: palette.accent) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (tagIcon != null) ...[
            Icon(tagIcon, size: 14, color: ink),
            const SizedBox(width: 4),
          ],
          Text(
            status,
            style: theme.textTheme.labelMedium?.copyWith(
              color: ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    // In use elsewhere: grey and faded, so the free ones stand out.
    final content = Opacity(
      opacity: used ? 0.5 : 1,
      child: Row(
        children: [
          Icon(icon, color: used ? scheme.onSurface : palette.accent),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                for (final e in effects) EffectRow(e, style: muted),
              ],
            ),
          ),
        ],
      ),
    );
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 0,
      color: selected
          ? palette.background
          : used
          ? scheme.surfaceContainerHighest
          : scheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected
              ? palette.accent
              : used
              ? Colors.transparent
              : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: selected || used ? null : onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            child: Row(
              children: [
                Expanded(child: content),
                const SizedBox(width: 8),
                tag,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
