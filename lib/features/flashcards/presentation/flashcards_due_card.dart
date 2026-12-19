import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/flashcard_providers.dart';

/// "3 flashcards to review" with a button, shown only when some are due.
class FlashcardsDueCard extends ConsumerWidget {
  const FlashcardsDueCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final due = ref.watch(dueFlashcardsProvider(null));
    if (due.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              const Icon(Icons.style, color: AppColors.study),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  l10n.flashcardsDue(due.length),
                  style: text.titleMedium,
                ),
              ),
              FilledButton(
                onPressed: () => context.push(AppRoutes.flashcardReview()),
                child: Text(l10n.reviewFlashcards),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
