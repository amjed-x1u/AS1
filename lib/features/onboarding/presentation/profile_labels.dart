import '../../../core/l10n/generated/app_localizations.dart';
import '../domain/user_profile.dart';

/// Turns profile choices into text in the user's language.
///
/// Keeping this out of the domain layer means the domain never depends on
/// Flutter or on translations.
extension AgeRangeLabel on AgeRange {
  String label(AppLocalizations l10n) => switch (this) {
    AgeRange.age16to17 => l10n.age16to17,
    AgeRange.age18to24 => l10n.age18to24,
    AgeRange.age25to34 => l10n.age25to34,
    AgeRange.age35plus => l10n.age35plus,
  };
}

extension GoalLabel on Goal {
  String label(AppLocalizations l10n) => switch (this) {
    Goal.study => l10n.goalStudy,
    Goal.fitness => l10n.goalFitness,
    Goal.mind => l10n.goalMind,
    Goal.habits => l10n.goalHabits,
  };
}

extension FitnessLevelLabel on FitnessLevel {
  String label(AppLocalizations l10n) => switch (this) {
    FitnessLevel.beginner => l10n.fitnessBeginner,
    FitnessLevel.intermediate => l10n.fitnessIntermediate,
    FitnessLevel.advanced => l10n.fitnessAdvanced,
  };
}

extension EquipmentLabel on Equipment {
  String label(AppLocalizations l10n) => switch (this) {
    Equipment.none => l10n.equipmentNone,
    Equipment.dumbbells => l10n.equipmentDumbbells,
    Equipment.pullUpBar => l10n.equipmentPullUpBar,
    Equipment.bands => l10n.equipmentBands,
    Equipment.gym => l10n.equipmentGym,
  };
}
