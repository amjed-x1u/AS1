/// Workouts: exercises and plans are content bundled with the app
/// (`assets/content/workouts.json`, English and Arabic). Only what the user
/// did is stored in the database.
library;

import '../../knowledge/domain/knowledge_card.dart' show LocalizedText;
import '../../onboarding/domain/user_profile.dart';

class Exercise {
  const Exercise({
    required this.id,
    required this.name,
    required this.level,
    required this.equipment,
    required this.cardio,
    required this.gentle,
    required this.steps,
    this.safety,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'],
    name: LocalizedText.fromJson(json['name']),
    level: FitnessLevel.values.byName(json['level']),
    equipment: {
      for (final e in json['equipment'] as List) Equipment.values.byName(e),
    },
    cardio: json['cardio'] as bool,
    gentle: json['gentle'] as bool,
    steps: LocalizedText.fromJson(json['steps']),
    safety: json['safety'] == null
        ? null
        : LocalizedText.fromJson(json['safety']),
  );

  final String id;
  final LocalizedText name;
  final FitnessLevel level;
  final Set<Equipment> equipment;
  final bool cardio;

  /// Low-impact enough for users whose safety check asked for caution.
  final bool gentle;
  final LocalizedText steps;
  final LocalizedText? safety;
}

/// One exercise in a plan: how many sets, and reps or seconds per set.
class WorkoutItem {
  const WorkoutItem({
    required this.exercise,
    required this.sets,
    this.reps,
    this.seconds,
    required this.restSeconds,
  });

  final Exercise exercise;
  final int sets;
  final int? reps;
  final int? seconds;
  final int restSeconds;
}

class WorkoutTemplate {
  const WorkoutTemplate({
    required this.id,
    required this.title,
    required this.summary,
    required this.level,
    required this.equipment,
    required this.cardio,
    required this.gentle,
    required this.minutes,
    required this.items,
  });

  factory WorkoutTemplate.fromJson(
    Map<String, dynamic> json,
    Map<String, Exercise> exercises,
  ) => WorkoutTemplate(
    id: json['id'],
    title: LocalizedText.fromJson(json['title']),
    summary: LocalizedText.fromJson(json['summary']),
    level: FitnessLevel.values.byName(json['level']),
    equipment: {
      for (final e in json['equipment'] as List) Equipment.values.byName(e),
    },
    cardio: json['cardio'] as bool,
    gentle: json['gentle'] as bool,
    minutes: json['minutes'] as int,
    items: [
      for (final i in json['items'] as List)
        WorkoutItem(
          exercise: exercises[i['exercise']]!,
          sets: i['sets'] as int,
          reps: i['reps'] as int?,
          seconds: i['seconds'] as int?,
          restSeconds: i['rest'] as int,
        ),
    ],
  );

  final String id;
  final LocalizedText title;
  final LocalizedText summary;
  final FitnessLevel level;
  final Set<Equipment> equipment;
  final bool cardio;
  final bool gentle;
  final int minutes;
  final List<WorkoutItem> items;

  int get totalSets => items.fold(0, (sum, i) => sum + i.sets);
}

/// A workout the user finished or stopped.
class WorkoutSession {
  const WorkoutSession({
    required this.id,
    required this.templateId,
    required this.startedAt,
    required this.endedAt,
    required this.setsDone,
    required this.setsPlanned,
    this.effort,
    this.notes,
  });

  final int id;
  final String templateId;
  final DateTime startedAt;
  final DateTime endedAt;
  final int setsDone;
  final int setsPlanned;
  final int? effort;
  final String? notes;

  /// At least half of the sets: enough to count as a workout for XP.
  bool get counts => setsDone * 2 >= setsPlanned && setsDone > 0;
}

/// Which plans fit a user, and which one to suggest.
abstract final class WorkoutPlanner {
  /// Plans the user has the equipment for. A gym has everything. Users whose
  /// safety check asked for caution only get gentle plans.
  static List<WorkoutTemplate> available(
    List<WorkoutTemplate> all,
    UserProfile profile,
  ) {
    final has = {...profile.equipment, Equipment.none};
    if (has.contains(Equipment.gym)) has.addAll(Equipment.values);
    return [
      for (final t in all)
        if (has.containsAll(t.equipment) &&
            (!profile.exerciseRestricted || t.gentle))
          t,
    ]..sort((a, b) => a.level.index.compareTo(b.level.index));
  }

  /// The best plan to start with today: one at the user's level, strength
  /// before cardio; otherwise the hardest plan below their level.
  static WorkoutTemplate? suggested(
    List<WorkoutTemplate> all,
    UserProfile profile,
  ) {
    final fits = available(
      all,
      profile,
    ).where((t) => t.level.index <= profile.fitnessLevel.index).toList();
    if (fits.isEmpty) return null;
    final atLevel = fits.where((t) => t.level == profile.fitnessLevel);
    final pool = atLevel.isNotEmpty ? atLevel.toList() : fits;
    final best = pool.reduce((a, b) => b.level.index > a.level.index ? b : a);
    return pool.firstWhere(
      (t) => t.level == best.level && !t.cardio && !t.gentle,
      orElse: () => pool.firstWhere((t) => t.level == best.level),
    );
  }
}

/// Quick filters for the list of plans on the Train tab.
enum PlanFilter {
  all,

  /// 15 minutes or less.
  short,
  strength,
  cardio,
  gentle;

  static const shortMinutes = 15;

  bool matches(WorkoutTemplate plan) => switch (this) {
    PlanFilter.all => true,
    PlanFilter.short => plan.minutes <= shortMinutes,
    PlanFilter.strength => !plan.cardio && !plan.gentle,
    PlanFilter.cardio => plan.cardio,
    PlanFilter.gentle => plan.gentle,
  };
}

/// When each plan was last done, counting only workouts with at least half
/// of their sets. [sessions] may be in any order.
Map<String, DateTime> lastDoneByPlan(Iterable<WorkoutSession> sessions) {
  final last = <String, DateTime>{};
  for (final s in sessions) {
    if (!s.counts) continue;
    final seen = last[s.templateId];
    if (seen == null || s.startedAt.isAfter(seen)) {
      last[s.templateId] = s.startedAt;
    }
  }
  return last;
}

/// Whole calendar days from [then] to [now]: 0 today, 1 yesterday.
int calendarDaysAgo(DateTime then, DateTime now) {
  final a = DateTime.utc(then.year, then.month, then.day);
  final b = DateTime.utc(now.year, now.month, now.day);
  return b.difference(a).inDays;
}
