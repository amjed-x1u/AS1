/// Plain models for the Study feature.
library;

/// A subject the user studies, such as "Biology".
class Subject {
  const Subject({
    required this.id,
    required this.name,
    required this.colorIndex,
  });

  final int id;
  final String name;

  /// Index into the app's subject palette (see `SubjectColors`).
  final int colorIndex;
}

/// One finished focus session.
class StudySession {
  const StudySession({
    required this.id,
    required this.subjectId,
    required this.plannedMinutes,
    required this.focusedMinutes,
    required this.startedAt,
    required this.endedAt,
    this.recallNotes,
    this.selfRating,
  });

  final int id;
  final int subjectId;
  final int plannedMinutes;

  /// Minutes actually focused, not counting pauses.
  final int focusedMinutes;
  final DateTime startedAt;
  final DateTime endedAt;

  /// What the user wrote from memory at the end (retrieval practice).
  final String? recallNotes;

  /// How well the user felt they understood, from 1 to 5.
  final int? selfRating;
}

/// The session lengths offered. 25 minutes is the classic "pomodoro".
const focusLengths = [25, 50];
