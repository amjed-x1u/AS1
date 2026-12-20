import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/primary_button.dart';
import '../../study/application/study_providers.dart';
import '../../study/domain/study.dart';
import '../application/flashcard_providers.dart';
import '../data/flashcard_repository.dart';
import '../domain/flashcard.dart';

/// Goes through the due flashcards one by one: question, then answer, then
/// "I knew it" or "Not yet". [subjectId] limits it to one subject.
class FlashcardReviewScreen extends ConsumerStatefulWidget {
  const FlashcardReviewScreen({super.key, this.subjectId});

  final int? subjectId;

  @override
  ConsumerState<FlashcardReviewScreen> createState() =>
      _FlashcardReviewScreenState();
}

class _FlashcardReviewScreenState extends ConsumerState<FlashcardReviewScreen> {
  /// The cards due when the review started, so answering one does not
  /// reshuffle the list.
  List<Flashcard>? _queue;
  int _index = 0;
  int _known = 0;
  bool _showAnswer = false;
  bool _saving = false;

  Future<void> _answer(bool knewIt) async {
    final card = _queue![_index];
    setState(() => _saving = true);
    await ref
        .read(flashcardRepositoryProvider)
        .review(card, knewIt: knewIt, now: ref.read(clockProvider)());
    if (!mounted) return;
    setState(() {
      if (knewIt) _known++;
      _index++;
      _showAnswer = false;
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    // Wait for the cards to load once, then keep the starting list.
    if (_queue == null && ref.watch(flashcardsProvider).hasValue) {
      _queue = ref.read(dueFlashcardsProvider(widget.subjectId));
    }
    final queue = _queue;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];

    Widget body;
    if (queue == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (queue.isEmpty || _index >= queue.length) {
      body = Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Icon(
              queue.isEmpty ? Icons.check_circle_outline : Icons.task_alt,
              size: 56,
              color: context.colors.study,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              queue.isEmpty
                  ? l10n.flashcardsNoneDue
                  : l10n.flashcardsReviewDone(_known, queue.length),
              textAlign: TextAlign.center,
              style: text.titleLarge,
            ),
            const Spacer(),
            PrimaryButton(label: l10n.done, onPressed: () => context.pop()),
          ],
        ),
      );
    } else {
      final card = queue[_index];
      final subject = subjects.where((s) => s.id == card.subjectId).firstOrNull;
      body = Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(
              value: _index / queue.length,
              color: context.colors.study,
              backgroundColor: context.colors.surfaceRaised,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              [
                '${_index + 1} / ${queue.length}',
                if (widget.subjectId == null && subject != null) subject.name,
              ].join(' · '),
              textDirection: TextDirection.ltr,
              textAlign: TextAlign.center,
              style: text.labelMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: SingleChildScrollView(
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          card.question,
                          textAlign: TextAlign.center,
                          style: text.headlineSmall,
                        ),
                        if (_showAnswer) ...[
                          const Divider(height: AppSpacing.xl),
                          Text(
                            card.answer,
                            textAlign: TextAlign.center,
                            style: text.titleMedium,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (!_showAnswer) ...[
              Text(
                l10n.flashcardsTip,
                textAlign: TextAlign.center,
                style: text.bodyMedium?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: l10n.showAnswer,
                onPressed: () => setState(() => _showAnswer = true),
              ),
            ] else
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _saving ? null : () => _answer(false),
                      child: Text(l10n.notYet),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: FilledButton(
                      onPressed: _saving ? null : () => _answer(true),
                      child: Text(l10n.knewIt),
                    ),
                  ),
                ],
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.flashcards)),
      body: SafeArea(child: body),
    );
  }
}
