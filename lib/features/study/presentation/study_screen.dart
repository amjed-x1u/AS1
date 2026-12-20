import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/tab_page.dart';
import '../application/active_focus.dart';
import '../../exams/presentation/exam_widgets.dart';
import '../../flashcards/presentation/flashcards_due_card.dart';
import '../application/study_providers.dart';
import '../domain/study.dart';
import 'resume_focus_card.dart';
import 'subject_editor.dart';

/// The Study tab: today's focus time, exam countdowns and the user's
/// subjects.
///
/// Tapping a subject opens a focus session for it.
class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final today = ref.watch(todaySessionsProvider).value ?? const [];
    final minutes = today.fold(0, (sum, s) => sum + s.focusedMinutes);
    final week = ref.watch(weekMinutesBySubjectProvider);
    final open = ref.watch(activeFocusSubjectProvider);
    final most = week.values.fold(0, (m, v) => v > m ? v : m);

    return TabPage(
      title: l10n.tabStudy,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showSubjectEditor(context),
        icon: const Icon(Icons.add),
        label: Text(l10n.addSubject),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          96, // room for the add button
        ),
        children: [
          const ResumeFocusCard(),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Icon(Icons.timer_outlined, color: context.colors.study),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.studyTodayMinutes(minutes),
                          style: text.titleMedium,
                        ),
                        Text(
                          l10n.studyTodaySessions(today.length),
                          style: text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const FlashcardsDueCard(),
          const SizedBox(height: AppSpacing.lg),
          const ExamsSection(),
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.subjectsTitle, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (subjects.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                l10n.noSubjects,
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
            ),
          for (final subject in subjects)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Card(
                child: ListTile(
                  contentPadding: const EdgeInsetsDirectional.only(
                    start: AppSpacing.md,
                    end: AppSpacing.xs,
                  ),
                  leading: CircleAvatar(
                    radius: 8,
                    backgroundColor: context.colors.subject(subject.colorIndex),
                  ),
                  title: Text(subject.name),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (week[subject.id] ?? 0) == 0
                            ? l10n.tapToFocus
                            : l10n.subjectWeekMinutes(week[subject.id]!),
                      ),
                      if (most > 0) ...[
                        const SizedBox(height: AppSpacing.xs),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                            value: (week[subject.id] ?? 0) / most,
                            minHeight: 5,
                            color: context.colors.subject(subject.colorIndex),
                            backgroundColor: context.colors.surfaceRaised,
                          ),
                        ),
                      ],
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: l10n.flashcards,
                        icon: const Icon(Icons.style_outlined),
                        onPressed: () =>
                            context.push(AppRoutes.flashcards(subject.id)),
                      ),
                      IconButton(
                        tooltip: l10n.subjectHistory,
                        icon: const Icon(Icons.history),
                        onPressed: () =>
                            context.push(AppRoutes.subjectHistory(subject.id)),
                      ),
                      IconButton(
                        tooltip: l10n.editSubject,
                        icon: const Icon(Icons.edit_outlined),
                        onPressed: () =>
                            showSubjectEditor(context, subject: subject),
                      ),
                    ],
                  ),
                  onTap: () {
                    // One session at a time, so the open one is never lost.
                    if (open != null && open.id != subject.id) {
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(
                            content: Text(l10n.focusFinishFirst(open.name)),
                          ),
                        );
                      return;
                    }
                    context.push(AppRoutes.focus(subject.id));
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }
}
