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
