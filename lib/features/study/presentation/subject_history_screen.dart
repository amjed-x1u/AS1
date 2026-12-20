import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/study_providers.dart';
import '../domain/study.dart';

/// One subject's past focus sessions, newest first, with what the user
/// wrote from memory at the end of each. Reading old notes back is a
/// quick way to review.
class SubjectHistoryScreen extends ConsumerWidget {
  const SubjectHistoryScreen({super.key, required this.subjectId});

  final int subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
    final sessions =
        ref.watch(subjectSessionsProvider(subjectId)).value ??
        const <StudySession>[];
    final minutes = sessions.fold(0, (sum, s) => sum + s.focusedMinutes);
    final color = subject == null
        ? context.colors.textSecondary
        : context.colors.subject(subject.colorIndex);

    return Scaffold(
      appBar: AppBar(title: Text(subject?.name ?? l10n.subjectHistory)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(l10n.subjectHistory, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xs),
          if (sessions.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                l10n.subjectHistoryEmpty,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            )
          else ...[
            Text(
              l10n.subjectHistoryTotal(sessions.length, minutes),
              style: text.bodyMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final session in sessions)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: _SessionCard(session: session, color: color),
              ),
          ],
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session, required this.color});

  final StudySession session;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final notes = session.recallNotes;
    final when =
        '${material.formatMediumDate(session.endedAt)} · '
        '${material.formatTimeOfDay(TimeOfDay.fromDateTime(session.endedAt))}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timer_outlined, size: 18, color: color),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    l10n.sessionFocused(session.focusedMinutes),
                    style: text.titleSmall,
                  ),
                ),
                Text(
                  when,
                  style: text.labelMedium?.copyWith(
                    color: context.colors.textSecondary,
                  ),
                ),
              ],
            ),
            if (session.selfRating != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.sessionRating(session.selfRating!),
                style: text.bodySmall?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Text(
              notes ?? l10n.sessionNoNotes,
              style: notes == null
                  ? text.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                      fontStyle: FontStyle.italic,
                    )
                  : text.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
