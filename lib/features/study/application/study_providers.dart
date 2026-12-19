import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../data/study_repository.dart';
import '../domain/study.dart';

/// All subjects, sorted by name, updated live.
final subjectsProvider = StreamProvider<List<Subject>>(
  (ref) => ref.watch(studyRepositoryProvider).watchSubjects(),
);

/// Sessions finished today (local time), newest first, updated live.
final todaySessionsProvider = StreamProvider<List<StudySession>>((ref) {
  final now = ref.watch(clockProvider)();
  final start = DateTime(now.year, now.month, now.day);
  final end = DateTime(now.year, now.month, now.day + 1);
  return ref.watch(studyRepositoryProvider).watchSessionsBetween(start, end);
});

/// The start of the last 7 days (6 days ago at midnight). It only changes
/// once a day, so queries that use it are not restarted every minute.
final weekStartProvider = Provider<DateTime>((ref) {
  final now = ref.watch(nowProvider);
  return DateTime(now.year, now.month, now.day - 6);
});

/// Sessions of the last 7 days (today included), updated live.
final weekSessionsProvider = StreamProvider<List<StudySession>>((ref) {
  final start = ref.watch(weekStartProvider);
  return ref
      .watch(studyRepositoryProvider)
      .watchSessionsBetween(start, start.add(const Duration(days: 8)));
});

/// Focused minutes per subject id over the last 7 days.
final weekMinutesBySubjectProvider = Provider<Map<int, int>>((ref) {
  final sessions = ref.watch(weekSessionsProvider).value ?? const [];
  final minutes = <int, int>{};
  for (final s in sessions) {
    minutes[s.subjectId] = (minutes[s.subjectId] ?? 0) + s.focusedMinutes;
  }
  return minutes;
});

/// The latest sessions of one subject, newest first, with their notes.
final subjectSessionsProvider = StreamProvider.autoDispose
    .family<List<StudySession>, int>(
      (ref, subjectId) =>
          ref.watch(studyRepositoryProvider).watchSubjectSessions(subjectId),
    );
