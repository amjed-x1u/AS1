import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/progression.dart';
import '../domain/xp_rules.dart';

/// Shows the level and a bar towards the next level.
class LevelCard extends StatelessWidget {
  const LevelCard({super.key, required this.level});

  final LevelProgress level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.military_tech_outlined, color: context.colors.study),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.levelLabel(level.level),
                    style: text.titleLarge,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(l10n.totalXp(level.totalXp), style: text.bodyMedium),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: level.fraction,
                minHeight: 8,
                color: context.colors.study,
                backgroundColor: context.colors.surfaceRaised,
                semanticsLabel: l10n.levelLabel(level.level),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.xpProgress(
                level.xpIntoLevel,
                level.xpNeeded,
                level.level + 1,
              ),
              style: text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// One row per attribute, with a bar compared with the strongest attribute.
class AttributeList extends StatelessWidget {
  const AttributeList({super.key, required this.scores});

  final Map<Attribute, int> scores;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final best = scores.values.fold(100, (a, b) => a > b ? a : b);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            for (final attribute in Attribute.values)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(
                      attribute.icon,
                      color: attribute.colorIn(context),
                      size: 22,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    SizedBox(
                      width: 110,
                      child: Text(attribute.label(l10n), style: text.bodyLarge),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: LinearProgressIndicator(
                          value: scores[attribute]! / best,
                          minHeight: 6,
                          color: attribute.colorIn(context),
                          backgroundColor: context.colors.surfaceRaised,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    SizedBox(
                      width: 44,
                      child: Text(
                        '${scores[attribute]}',
                        textAlign: TextAlign.end,
                        style: text.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

extension AttributeLook on Attribute {
  String label(AppLocalizations l10n) => switch (this) {
    Attribute.intelligence => l10n.attrIntelligence,
    Attribute.strength => l10n.attrStrength,
    Attribute.endurance => l10n.attrEndurance,
    Attribute.focus => l10n.attrFocus,
    Attribute.discipline => l10n.attrDiscipline,
    Attribute.consistency => l10n.attrConsistency,
  };

  IconData get icon => switch (this) {
    Attribute.intelligence => Icons.psychology_outlined,
    Attribute.strength => Icons.fitness_center,
    Attribute.endurance => Icons.directions_run,
    Attribute.focus => Icons.center_focus_strong_outlined,
    Attribute.discipline => Icons.self_improvement,
    Attribute.consistency => Icons.event_repeat,
  };

  /// Each attribute takes the color of the pillar it belongs to.
  Color colorIn(BuildContext context) => switch (this) {
    Attribute.intelligence => context.colors.study,
    Attribute.focus => context.colors.mind,
    Attribute.strength || Attribute.endurance => context.colors.fitness,
    Attribute.discipline || Attribute.consistency => context.colors.discipline,
  };
}
