import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/user_profile.dart';

/// Answers collected across the onboarding screens, before they are saved.
class OnboardingDraft {
  const OnboardingDraft({
    this.displayName = '',
    this.ageRange,
    this.isUnder16 = false,
    this.goals = const {},
    this.fitnessLevel = FitnessLevel.beginner,
    this.equipment = const {Equipment.none},
    this.doctorAdvisedAgainst,
    this.hasSymptoms,
  });

  final String displayName;
  final AgeRange? ageRange;

  /// Under-16 users are not supported yet; nothing about them is saved.
  final bool isUnder16;
  final Set<Goal> goals;
  final FitnessLevel fitnessLevel;
  final Set<Equipment> equipment;

  /// Safety answers: `null` until the user answers.
  final bool? doctorAdvisedAgainst;
  final bool? hasSymptoms;

  bool get canContinueFromProfile => ageRange != null && !isUnder16;
  bool get safetyAnswered =>
      doctorAdvisedAgainst != null && hasSymptoms != null;
  bool get exerciseRestricted =>
      doctorAdvisedAgainst == true || hasSymptoms == true;

  OnboardingDraft copyWith({
    String? displayName,
    AgeRange? ageRange,
    bool? isUnder16,
    Set<Goal>? goals,
    FitnessLevel? fitnessLevel,
    Set<Equipment>? equipment,
    bool? doctorAdvisedAgainst,
    bool? hasSymptoms,
  }) => OnboardingDraft(
    displayName: displayName ?? this.displayName,
    ageRange: ageRange ?? this.ageRange,
    isUnder16: isUnder16 ?? this.isUnder16,
    goals: goals ?? this.goals,
    fitnessLevel: fitnessLevel ?? this.fitnessLevel,
    equipment: equipment ?? this.equipment,
    doctorAdvisedAgainst: doctorAdvisedAgainst ?? this.doctorAdvisedAgainst,
    hasSymptoms: hasSymptoms ?? this.hasSymptoms,
  );

  UserProfile toProfile(DateTime now) {
    final name = displayName.trim();
    return UserProfile(
      displayName: name.isEmpty ? null : name,
      ageRange: ageRange!,
      goals: goals,
      fitnessLevel: fitnessLevel,
      equipment: equipment,
      exerciseRestricted: exerciseRestricted,
      createdAt: now,
    );
  }
}

class OnboardingDraftController extends Notifier<OnboardingDraft> {
  @override
  OnboardingDraft build() => const OnboardingDraft();

  void setName(String value) => state = state.copyWith(displayName: value);

  void chooseAge(AgeRange range) =>
      state = state.copyWith(ageRange: range, isUnder16: false);

  void chooseUnder16() => state = OnboardingDraft(
    displayName: state.displayName,
    isUnder16: true,
    goals: state.goals,
    fitnessLevel: state.fitnessLevel,
    equipment: state.equipment,
  );

  void toggleGoal(Goal goal) => state = state.copyWith(
    goals: state.goals.contains(goal)
        ? ({...state.goals}..remove(goal))
        : {...state.goals, goal},
  );

  void setFitnessLevel(FitnessLevel level) =>
      state = state.copyWith(fitnessLevel: level);

  /// "No equipment" and real equipment exclude each other.
  void toggleEquipment(Equipment item) {
    final current = {...state.equipment};
    if (item == Equipment.none) {
      state = state.copyWith(equipment: {Equipment.none});
      return;
    }
    current.remove(Equipment.none);
    current.contains(item) ? current.remove(item) : current.add(item);
    state = state.copyWith(
      equipment: current.isEmpty ? {Equipment.none} : current,
    );
  }

  void answerDoctor(bool value) =>
      state = state.copyWith(doctorAdvisedAgainst: value);

  void answerSymptoms(bool value) => state = state.copyWith(hasSymptoms: value);
}

final onboardingDraftProvider =
    NotifierProvider<OnboardingDraftController, OnboardingDraft>(
      OnboardingDraftController.new,
    );
