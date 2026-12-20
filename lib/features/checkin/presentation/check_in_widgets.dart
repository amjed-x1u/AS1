import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../application/check_in_providers.dart';
import '../domain/check_in.dart';

/// The words for a score from 1 to 5.
String scoreLabel(AppLocalizations l10n, int score) => switch (score) {
  1 => l10n.score1,
  2 => l10n.score2,
  3 => l10n.score3,
  4 => l10n.score4,
  _ => l10n.score5,
};

/// On Today: asks for the check-in, or shows today's answers.
class CheckInCard extends ConsumerWidget {
  const CheckInCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final today = ref.watch(todayCheckInProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.self_improvement, color: context.colors.mind),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.checkInTitle, style: text.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    today == null
                        ? l10n.checkInPrompt
                        : '${l10n.checkInDoneLine}\n'
                              '${l10n.checkInMood}: '
                              '${scoreLabel(l10n, today.mood)} · '
                              '${l10n.checkInEnergy}: '
                              '${scoreLabel(l10n, today.energy)}',
                    style: text.bodyMedium?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            today == null
                ? FilledButton(
                    onPressed: () => context.push(AppRoutes.checkIn),
                    child: Text(l10n.checkInStart),
                  )
                : TextButton(
                    onPressed: () => context.push(AppRoutes.checkIn),
                    child: Text(l10n.checkInEdit),
                  ),
          ],
        ),
      ),
    );
  }
}

/// On Progress: the last 7 days of check-ins and their averages.
class CheckInWeekCard extends ConsumerWidget {
  const CheckInWeekCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final week = ref.watch(weekCheckInsProvider);
    final summary = CheckInSummary.of(week);
    String one(double v) => v.toStringAsFixed(1);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(l10n.checkInWeekTitle, style: text.titleMedium),
            ),
            Text(
              l10n.checkInCount(summary.count),
              style: text.labelLarge?.copyWith(color: context.colors.mind),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: summary.count == 0
                ? Text(l10n.checkInWeekEmpty, style: text.bodyMedium)
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _ScoreRow(
                        label: l10n.checkInMood,
                        value: summary.averageMood,
                        color: context.colors.mind,
                      ),
                      _ScoreRow(
                        label: l10n.checkInEnergy,
                        value: summary.averageEnergy,
                        color: context.colors.discipline,
                      ),
                      _ScoreRow(
                        label: l10n.checkInSleep,
                        value: summary.averageSleep,
                        color: context.colors.study,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        l10n.checkInAverages(
                          one(summary.averageMood),
                          one(summary.averageEnergy),
                          one(summary.averageSleep),
                        ),
                        style: text.bodySmall?.copyWith(
                          color: context.colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        if (summary.showSupportNote) ...[
          const SizedBox(height: AppSpacing.sm),
          NoticeCard(
            text: l10n.checkInSupport,
            color: context.colors.mind,
            icon: Icons.favorite_outline,
          ),
        ],
      ],
    );
  }
}

class _ScoreRow extends StatelessWidget {
  const _ScoreRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: text.bodyMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: value / CheckIn.maxScore,
                minHeight: 8,
                color: color,
                backgroundColor: context.colors.surfaceRaised,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
