import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../application/knowledge_providers.dart';
import '../application/review_controller.dart';
import 'knowledge_widgets.dart';

/// A spaced review of one card: its questions again, from memory.
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final card = ref.watch(knowledgeCardProvider(cardId)).value;
    final progress = ref.watch(cardProgressProvider).value?[cardId];
    final state = ref.watch(reviewControllerProvider(cardId));
    final controller = ref.read(reviewControllerProvider(cardId).notifier);
    final result = state.result;
    final due = ref.watch(dueReviewsProvider);

    if (card == null || progress == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: card == null && ref.watch(knowledgeCardsProvider).isLoading
              ? const CircularProgressIndicator()
              : Text(l10n.cardNotFound),
        ),
      );
    }

    final Widget button;
    if (result == null) {
      button = PrimaryButton(
        label: l10n.checkAnswers,
        onPressed: state.answers.length == card.questions.length
            ? () => controller.submit(card, progress)
            : null,
      );
    } else {
      // Go straight on to the next due card, if there is one.
      final next = due.where((c) => c.id != cardId).firstOrNull;
      button = PrimaryButton(
        label: next == null ? l10n.backToLearn : l10n.startReview,
        onPressed: () => next == null
            ? context.pop()
            : context.pushReplacement(AppRoutes.review(next.id)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${l10n.reviewTitle}: ${card.title.of(lang)}'),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  if (result == null)
                    Text(
                      l10n.reviewIntro,
                      style: text.bodyLarge?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    )
                  else
                    _ResultBox(result: result),
                  const SizedBox(height: AppSpacing.md),
                  for (var i = 0; i < card.questions.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: QuestionView(
                        number: i + 1,
                        question: card.questions[i],
                        selected: state.answers[i],
                        reveal: result != null,
                        onSelect: result != null
                            ? null
                            : (option) => controller.answer(i, option),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                AppSpacing.md,
              ),
              child: button,
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultBox extends StatelessWidget {
  const _ResultBox({required this.result});

  final ReviewResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lines = <String>[
      if (result.mastered)
        l10n.reviewMastered
      else if (result.passed)
        l10n.reviewPassed
      else
        l10n.reviewFailed,
      if (result.xp > 0) l10n.xpReviewLine(result.xp),
      if (result.nextReviewAt != null)
        l10n.nextReviewOn(
          MaterialLocalizations.of(context)
              .formatMediumDate(result.nextReviewAt!),
        ),
    ];
    return NoticeCard(
      text: lines.join('\n'),
      color: result.passed ? context.colors.fitness : context.colors.discipline,
      icon: result.passed ? Icons.check_circle_outline : Icons.replay,
    );
  }
}
