import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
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

/// The flashcards of one subject: how many are due, and the full list.
class FlashcardsScreen extends ConsumerWidget {
  const FlashcardsScreen({super.key, required this.subjectId});

  final int subjectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
    final subject = subjects.where((s) => s.id == subjectId).firstOrNull;
    final all = ref.watch(flashcardsProvider).value ?? const <Flashcard>[];
    final cards = [
      for (final c in all)
        if (c.subjectId == subjectId) c,
    ];
    final due = ref.watch(dueFlashcardsProvider(subjectId));
    final now = ref.watch(nowProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          subject == null
              ? l10n.flashcards
              : '${l10n.flashcards}: ${subject.name}',
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showFlashcardEditor(context, subjectId: subjectId),
        icon: const Icon(Icons.add),
        label: Text(l10n.addFlashcard),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.md,
          AppSpacing.md,
          AppSpacing.md,
          96, // room above the add button
        ),
        children: [
          Text(
            l10n.flashcardsIntro,
            style: text.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          if (due.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    Icon(Icons.style, color: context.colors.study),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        l10n.flashcardsDue(due.length),
                        style: text.titleMedium,
                      ),
                    ),
                    FilledButton(
                      onPressed: () => context.push(
                        AppRoutes.flashcardReview(subjectId: subjectId),
                      ),
                      child: Text(l10n.reviewFlashcards),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (cards.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                l10n.flashcardsEmpty,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(
                  color: context.colors.textSecondary,
                ),
              ),
            ),
          for (final card in cards)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Card(
                child: ListTile(
                  title: Text(card.question),
                  subtitle: Text(
                    card.isDue(now)
                        ? l10n.flashcardDueNow
                        : l10n.flashcardNext(
                            MaterialLocalizations.of(context)
                                .formatMediumDate(card.dueAt),
                          ),
                  ),
                  trailing: const Icon(Icons.edit_outlined),
                  onTap: () => showFlashcardEditor(
                    context,
                    subjectId: subjectId,
                    card: card,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Opens a sheet to add a flashcard, or to edit or delete [card].
Future<void> showFlashcardEditor(
  BuildContext context, {
  required int subjectId,
  Flashcard? card,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  builder: (_) => _FlashcardEditor(subjectId: subjectId, card: card),
);

class _FlashcardEditor extends ConsumerStatefulWidget {
  const _FlashcardEditor({required this.subjectId, this.card});

  final int subjectId;
  final Flashcard? card;

  @override
  ConsumerState<_FlashcardEditor> createState() => _FlashcardEditorState();
}

class _FlashcardEditorState extends ConsumerState<_FlashcardEditor> {
  late final _question = TextEditingController(text: widget.card?.question);
  late final _answer = TextEditingController(text: widget.card?.answer);

  @override
  void dispose() {
    _question.dispose();
    _answer.dispose();
    super.dispose();
  }

  bool get _valid =>
      _question.text.trim().isNotEmpty && _answer.text.trim().isNotEmpty;

  Future<void> _save() async {
    final repo = ref.read(flashcardRepositoryProvider);
    final card = widget.card;
    if (card == null) {
      await repo.add(
        subjectId: widget.subjectId,
        question: _question.text,
        answer: _answer.text,
        now: ref.read(clockProvider)(),
      );
    } else {
      await repo.updateText(card.id, _question.text, _answer.text);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteFlashcard),
        content: Text(widget.card!.question),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (sure != true) return;
    await ref.read(flashcardRepositoryProvider).delete(widget.card!.id);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.lg,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.card == null ? l10n.addFlashcard : l10n.editFlashcard,
              style: text.titleLarge,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _question,
              autofocus: widget.card == null,
              maxLength: 300,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.flashcardQuestion,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.sm),
            TextField(
              controller: _answer,
              maxLength: 1000,
              minLines: 2,
              maxLines: 6,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.flashcardAnswer,
                border: const OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.md),
            PrimaryButton(label: l10n.save, onPressed: _valid ? _save : null),
            if (widget.card != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Center(
                child: TextButton.icon(
                  onPressed: _delete,
                  style: TextButton.styleFrom(
                    foregroundColor: context.colors.error,
                  ),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.deleteFlashcard),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
