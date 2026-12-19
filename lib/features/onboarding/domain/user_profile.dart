/// The user's profile, created during onboarding.
///
/// This is a plain Dart class: no Flutter, no database. That makes it easy to
/// test and lets the storage change (local database now, Supabase later)
/// without touching the rest of the app.
library;

/// Age ranges instead of a birth date: we only collect what we need.
enum AgeRange { age16to17, age18to24, age25to34, age35plus }

/// The four pillars a user can choose to focus on.
enum Goal { study, fitness, mind, habits }

enum FitnessLevel { beginner, intermediate, advanced }

enum Equipment { none, dumbbells, pullUpBar, bands, gym }

class UserProfile {
  const UserProfile({
    this.displayName,
    required this.ageRange,
    this.goals = const {},
    this.fitnessLevel = FitnessLevel.beginner,
    this.equipment = const {Equipment.none},
    this.exerciseRestricted = false,
    required this.createdAt,
  });

  /// Optional. Screens show a neutral greeting when it is missing.
  final String? displayName;
  final AgeRange ageRange;
  final Set<Goal> goals;
  final FitnessLevel fitnessLevel;
  final Set<Equipment> equipment;

  /// True when the safety check suggested gentle activity only.
  final bool exerciseRestricted;
  final DateTime createdAt;

  /// A copy with some fields changed. Pass `displayName: () => null` to
  /// remove the name.
  UserProfile copyWith({
    String? Function()? displayName,
    Set<Goal>? goals,
    FitnessLevel? fitnessLevel,
    Set<Equipment>? equipment,
    bool? exerciseRestricted,
  }) => UserProfile(
    displayName: displayName != null ? displayName() : this.displayName,
    ageRange: ageRange,
    goals: goals ?? this.goals,
    fitnessLevel: fitnessLevel ?? this.fitnessLevel,
    equipment: equipment ?? this.equipment,
    exerciseRestricted: exerciseRestricted ?? this.exerciseRestricted,
    createdAt: createdAt,
  );

  @override
  bool operator ==(Object other) =>
      other is UserProfile &&
      other.displayName == displayName &&
      other.ageRange == ageRange &&
      _sameSet(other.goals, goals) &&
      other.fitnessLevel == fitnessLevel &&
      _sameSet(other.equipment, equipment) &&
      other.exerciseRestricted == exerciseRestricted &&
      // The database returns local time; compare the moment, not the zone.
      other.createdAt.isAtSameMomentAs(createdAt);

  @override
  int get hashCode => Object.hash(
    displayName,
    ageRange,
    Object.hashAllUnordered(goals),
    fitnessLevel,
    Object.hashAllUnordered(equipment),
    exerciseRestricted,
    createdAt.microsecondsSinceEpoch,
  );

  static bool _sameSet<T>(Set<T> a, Set<T> b) =>
      a.length == b.length && a.containsAll(b);
}
