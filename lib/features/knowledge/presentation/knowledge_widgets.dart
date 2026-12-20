import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../domain/card_progress.dart';
import '../domain/knowledge_card.dart';

/// The language of the app right now ("en" or "ar"), to pick card text.
String contentLanguage(BuildContext context) =>
    Localizations.localeOf(context).languageCode;

extension KnowledgeCardLook on KnowledgeCard {
  /// Card content names its icon as text; this maps it to a real icon.
  IconData get iconData => switch (icon) {
    'fitness_center' => Icons.fitness_center,
    'psychology' => Icons.psychology_outlined,
    'event_repeat' => Icons.event_repeat,
    'bedtime' => Icons.bedtime_outlined,
    'monitor_heart' => Icons.monitor_heart_outlined,
    'center_focus_strong' => Icons.center_focus_strong,
    'shuffle' => Icons.shuffle,
    'record_voice_over' => Icons.record_voice_over_outlined,
    'directions_walk' => Icons.directions_walk,
    'restaurant' => Icons.restaurant,
    'repeat' => Icons.repeat,
    'flag' => Icons.flag_outlined,
    'menu_book' => Icons.menu_book_outlined,
    'image' => Icons.image_outlined,
    'coffee' => Icons.coffee_outlined,
    'air' => Icons.air,
    'local_fire_department' => Icons.local_fire_department_outlined,
    'phonelink_erase' => Icons.phonelink_erase,
    'track_changes' => Icons.track_changes,
    'schedule' => Icons.schedule,
    'directions_run' => Icons.directions_run,
    _ => Icons.lightbulb_outline,
  };
}

/// Where a card stands for the user, as shown on its badge.
enum CardBadge { fresh, due, done, mastered }

CardBadge badgeFor(CardProgress? progress, DateTime now) {
  if (progress == null) return CardBadge.fresh;
  if (progress.status == CardStatus.mastered) return CardBadge.mastered;
  return progress.isDue(now) ? CardBadge.due : CardBadge.done;
}

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.badge});

  final CardBadge badge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, color) = switch (badge) {
      CardBadge.fresh => (l10n.cardStatusNew, context.colors.study),
      CardBadge.due => (l10n.cardStatusDue, context.colors.discipline),
      CardBadge.done => (l10n.cardStatusReviewing, context.colors.fitness),
      CardBadge.mastered => (l10n.cardStatusMastered, context.colors.mind),
    };
    return _Pill(label: label, color: color);
  }
}

/// How strong the science is. Every card shows it, so users can tell a
/// well-tested idea from a newer one.
class EvidenceChip extends StatelessWidget {
  const EvidenceChip({super.key, required this.level});

  final EvidenceLevel level;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final label = switch (level) {
      EvidenceLevel.established => l10n.evidenceEstablished,
      EvidenceLevel.emerging => l10n.evidenceEmerging,
      EvidenceLevel.hypothesis => l10n.evidenceHypothesis,
    };
    return _Pill(
      label: label,
      color: context.colors.textSecondary,
      icon: Icons.science_outlined,
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.label, required this.color, this.icon});

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium
                ?.copyWith(color: color),
          ),
        ],
      ),
    );
  }
}

/// One multiple-choice question.
///
/// With [reveal] off, it only shows which option is picked. With [reveal]
/// on, it marks the correct option green, a wrong pick red, and explains.
class QuestionView extends StatelessWidget {
  const QuestionView({
    super.key,
    required this.number,
    required this.question,
    required this.selected,
    required this.reveal,
    this.onSelect,
  });

  final int number;
  final CardQuestion question;
  final int? selected;
  final bool reveal;
  final ValueChanged<int>? onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = contentLanguage(context);
    final text = Theme.of(context).textTheme;
    final correct = selected == question.answer;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$number. ${question.prompt.of(lang)}',
              style: text.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (var i = 0; i < question.options.length; i++)
              _OptionTile(
                label: question.options[i].of(lang),
                state: _optionState(i),
                onTap: onSelect == null ? null : () => onSelect!(i),
              ),
            if (reveal && selected != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                correct ? l10n.answerCorrect : l10n.answerWrong,
                style: text.titleSmall?.copyWith(
                  color: correct
                      ? context.colors.fitness
                      : context.colors.error,
                ),
              ),
              Text(question.explanation.of(lang), style: text.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }

  _OptionState _optionState(int i) {
    if (!reveal) {
      return i == selected ? _OptionState.picked : _OptionState.plain;
    }
    if (i == question.answer) return _OptionState.right;
    if (i == selected) return _OptionState.wrong;
    return _OptionState.plain;
  }
}

enum _OptionState { plain, picked, right, wrong }

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.state, this.onTap});

  final String label;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (color, icon) = switch (state) {
      _OptionState.plain => (
        context.colors.outline,
        Icons.radio_button_unchecked,
      ),
      _OptionState.picked => (context.colors.study, Icons.radio_button_checked),
      _OptionState.right => (context.colors.fitness, Icons.check_circle),
      _OptionState.wrong => (context.colors.error, Icons.cancel),
    };
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Material(
        color: state == _OptionState.plain
            ? Colors.transparent
            : color.withValues(alpha: 0.12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.minTouchTarget,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              child: Row(
                children: [
                  Icon(icon, size: 20, color: color),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(child: Text(label)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The card's sources, so users can check the science themselves.
class SourcesList extends StatelessWidget {
  const SourcesList({super.key, required this.card});

  final KnowledgeCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.sourcesTitle, style: text.titleSmall),
        const SizedBox(height: AppSpacing.xs),
        for (final s in card.sources)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.xs),
            child: SelectableText(
              '${s.title}\n${s.url}',
              style: text.bodySmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
      ],
    );
  }
}

/// A banner that leads to due reviews. Used on Learn and Today.
class ReviewsDueBanner extends StatelessWidget {
  const ReviewsDueBanner({
    super.key,
    required this.count,
    required this.buttonLabel,
    required this.onPressed,
  });

  final int count;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      color: context.colors.discipline.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(Icons.event_repeat, color: context.colors.discipline),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.reviewsDue(count), style: text.titleMedium),
                  Text(l10n.reviewsDueBody, style: text.bodyMedium),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            FilledButton(onPressed: onPressed, child: Text(buttonLabel)),
          ],
        ),
      ),
    );
  }
}
