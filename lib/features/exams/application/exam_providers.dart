import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../data/exam_repository.dart';
import '../domain/exam.dart';

final _allExamsProvider = StreamProvider<List<Exam>>(
  (ref) => ref.watch(examRepositoryProvider).watchAll(),
);

/// Exams from today on, soonest first.
final upcomingExamsProvider = Provider<List<Exam>>(
  (ref) => upcomingExams(
    ref.watch(_allExamsProvider).value ?? const [],
    ref.watch(nowProvider),
  ),
);
