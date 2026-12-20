import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../progression/presentation/progression_widgets.dart';
import '../application/quest_providers.dart';
import '../domain/quest.dart';

extension QuestLook on Quest {
  String title(AppLocalizations l10n) => switch (kind) {
    QuestKind.learnCard => l10n.questLearnCard,
    QuestKind.reviewCard => l10n.questReviewCard,
    QuestKind.focus25 => l10n.questFocus25,
    QuestKind.selfTest => l10n.questSelfTest,
    QuestKind.workout => l10n.questWorkout,
    QuestKind.checkIn => l10n.questCheckIn,
  };

  String hint(AppLocalizations l10n) => switch (kind) {
    QuestKind.learnCard => l10n.questLearnCardHint,
    QuestKind.reviewCard => l10n.questReviewCardHint,
    QuestKind.focus25 => l10n.questFocus25Hint,
    QuestKind.selfTest => l10n.questSelfTestHint,
    QuestKind.workout => l10n.questWorkoutHint,
    QuestKind.checkIn => l10n.questCheckInHint,
  };

  /// The tab where the quest is done.
  String get route => switch (kind) {
    QuestKind.learnCard || QuestKind.reviewCard => AppRoutes.learn,
    QuestKind.focus25 || QuestKind.selfTest => AppRoutes.study,
    QuestKind.workout => AppRoutes.train,
    QuestKind.checkIn => AppRoutes.checkIn,
  };

  /// Tabs are switched to; the check-in opens on top, so Back returns here.
  bool get opensOnTop => kind == QuestKind.checkIn;
}

/// One quest: open it, claim its bonus, or see that it was claimed.
class QuestTile extends ConsumerStatefulWidget {
  const QuestTile({super.key, required this.status});

  final QuestStatus status;

  @override
  ConsumerState<QuestTile> createState() => _QuestTileState();
}

class _QuestTileState extends ConsumerState<QuestTile> {
  bool _claiming = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final status = widget.status;
    final quest = status.quest;
    final color = quest.attribute.colorIn(context);

    final Widget action;
    if (status.claimed) {
      action = Text(
        l10n.questClaimed,
        style: text.labelLarge?.copyWith(color: context.colors.fitness),
      );
    } else if (status.done) {
      action = FilledButton(
        onPressed: _claiming
            ? null
            : () async {
                setState(() => _claiming = true);
                await ref.read(questClaimerProvider)(quest);
                if (mounted) setState(() => _claiming = false);
              },
        style: FilledButton.styleFrom(backgroundColor: context.colors.fitness),
        child: Text(l10n.questClaim),
      );
    } else {
      action = OutlinedButton(
        onPressed: () => quest.opensOnTop
            ? context.push(quest.route)
            : context.go(quest.route),
        child: Text(l10n.questGo),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(
              status.done ? Icons.check_circle : Icons.radio_button_unchecked,
              color: status.done ? context.colors.fitness : color,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(quest.title(l10n), style: text.titleMedium),
                  Text(quest.hint(l10n), style: text.bodyMedium),
                  const SizedBox(height: 2),
                  Text(
                    l10n.questBonus(20, quest.attribute.label(l10n)),
                    style: text.labelMedium?.copyWith(color: color),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            action,
          ],
        ),
      ),
    );
  }
}
