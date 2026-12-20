import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../onboarding/application/profile_controller.dart';
import '../../progression/domain/progression.dart';
import '../../progression/presentation/progression_widgets.dart';
import '../application/card_flow_controller.dart';
import '../application/knowledge_providers.dart';
import '../application/saved_cards_controller.dart';
import '../domain/card_progress.dart';
import '../domain/knowledge_card.dart';
import 'knowledge_widgets.dart';

/// One Knowledge Card.
///
/// A new card runs the full Knowledge-to-Action loop. A completed card shows
/// the idea again, the user's reflection and the review schedule.
class CardScreen extends ConsumerWidget {
  const CardScreen({super.key, required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cardAsync = ref.watch(knowledgeCardProvider(cardId));
    final progressAsync = ref.watch(cardProgressProvider);
    final flow = ref.watch(cardFlowControllerProvider(cardId));
    final card = cardAsync.value;
    final lang = contentLanguage(context);

    Widget body;
    if (cardAsync.isLoading || progressAsync.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (card == null) {
      body = Center(child: Text(l10n.cardNotFound));
    } else {
      final progress = progressAsync.value?[cardId];
      // Once the flow saved the card, its progress exists too; keep showing
      // the flow's "done" step instead of jumping to the completed view.
      body = (progress != null && flow.step == CardStep.read)
          ? _CompletedView(card: card, progress: progress)
          : _Flow(card: card, flow: flow);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(card?.title.of(lang) ?? ''),
        automaticallyImplyLeading: flow.step != CardStep.done,
        actions: [if (card != null) _SaveButton(cardId: card.id)],
      ),
      body: SafeArea(child: body),
    );
  }
}

class _Flow extends ConsumerWidget {
  const _Flow({required this.card, required this.flow});

  final KnowledgeCard card;
  final CardFlowState flow;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(cardFlowControllerProvider(card.id).notifier);
    return Column(
      children: [
        if (flow.step != CardStep.done) _StepIndicator(step: flow.step),
        Expanded(
          child: switch (flow.step) {
            CardStep.read => _ReadStep(card: card, controller: controller),
            CardStep.check => _CheckStep(
              card: card,
              flow: flow,
              controller: controller,
            ),
            CardStep.act => _ActStep(card: card, controller: controller),
            CardStep.reflect => _ReflectStep(
              card: card,
              flow: flow,
              controller: controller,
            ),
            CardStep.done => _DoneStep(flow: flow),
          },
        ),
      ],
    );
  }
}

/// Read, Check, Act, Reflect, with the current step highlighted.
class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});

  final CardStep step;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final labels = [
      l10n.stepRead,
      l10n.stepCheck,
      l10n.stepAct,
      l10n.stepReflect,
    ];
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.sm,
        AppSpacing.md,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Column(
                  children: [
                    Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: i <= step.index
                            ? context.colors.mind
                            : context.colors.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      labels[i],
                      style: text.labelMedium?.copyWith(
                        color: i == step.index
                            ? context.colors.textPrimary
                            : context.colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A scrolling page with the main button fixed at the bottom.
class _StepPage extends StatelessWidget {
  const _StepPage({required this.children, required this.button});

  final List<Widget> children;
  final Widget button;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: children,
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
    );
  }
}

class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.card});

  final KnowledgeCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.xs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            EvidenceChip(level: card.evidence),
            Text(
              '${l10n.cardMinutes(card.minutes)} · ${card.attribute.label(l10n)}',
              style: text.labelMedium?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          card.summary.of(lang),
          style: text.titleMedium?.copyWith(
            color: card.attribute.colorIn(context),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(card.body.of(lang), style: text.bodyLarge?.copyWith(height: 1.5)),
      ],
    );
  }
}

class _ReadStep extends StatelessWidget {
  const _ReadStep({required this.card, required this.controller});

  final KnowledgeCard card;
  final CardFlowController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StepPage(
      button: PrimaryButton(
        label: l10n.checkUnderstanding,
        onPressed: controller.startCheck,
      ),
      children: [
        _CardHeader(card: card),
        const SizedBox(height: AppSpacing.lg),
        SourcesList(card: card),
      ],
    );
  }
}

class _CheckStep extends StatelessWidget {
  const _CheckStep({
    required this.card,
    required this.flow,
    required this.controller,
  });

  final KnowledgeCard card;
  final CardFlowState flow;
  final CardFlowController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StepPage(
      button: PrimaryButton(
        label: l10n.continueToAction,
        onPressed: flow.allAnswered(card)
            ? () => controller.startAction(card)
            : null,
      ),
      children: [
        for (var i = 0; i < card.questions.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: QuestionView(
              number: i + 1,
              question: card.questions[i],
              selected: flow.answers[i],
              reveal: flow.answers.containsKey(i),
              onSelect: flow.answers.containsKey(i)
                  ? null
                  : (option) => controller.answer(i, option),
            ),
          ),
      ],
    );
  }
}

class _ActStep extends ConsumerWidget {
  const _ActStep({required this.card, required this.controller});

  final KnowledgeCard card;
  final CardFlowController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    final action = card.action;
    final restricted =
        ref.watch(profileControllerProvider).value?.exerciseRestricted ?? false;
    final useGentle = restricted && action.gentle != null;

    return _StepPage(
      button: Column(
        children: [
          PrimaryButton(
            label: l10n.actionDone,
            onPressed: () => controller.completeAction(card),
          ),
          TextButton(
            onPressed: () => context.pop(),
            child: Text(l10n.actionLater),
          ),
        ],
      ),
      children: [
        Text(l10n.actionTitle, style: text.headlineSmall),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.actionMinutes(action.minutes),
          style: text.bodyMedium?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.md),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Text(
              (useGentle ? action.gentle! : action.instructions).of(lang),
              style: text.bodyLarge?.copyWith(height: 1.5),
            ),
          ),
        ),
        if (useGentle) ...[
          const SizedBox(height: AppSpacing.md),
          NoticeCard(text: l10n.gentleNote, color: context.colors.study),
        ],
        if (action.safety != null) ...[
          const SizedBox(height: AppSpacing.md),
          NoticeCard(
            text: action.safety!.of(lang),
            color: context.colors.discipline,
            icon: Icons.health_and_safety_outlined,
          ),
        ],
      ],
    );
  }
}

class _ReflectStep extends StatefulWidget {
  const _ReflectStep({
    required this.card,
    required this.flow,
    required this.controller,
  });

  final KnowledgeCard card;
  final CardFlowState flow;
  final CardFlowController controller;

  @override
  State<_ReflectStep> createState() => _ReflectStepState();
}

class _ReflectStepState extends State<_ReflectStep> {
  final _text = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lang = contentLanguage(context);
    return _StepPage(
      button: PrimaryButton(
        label: l10n.finishCard,
        onPressed: _saving
            ? null
            : () async {
                setState(() => _saving = true);
                await widget.controller.finish(widget.card, _text.text);
              },
      ),
      children: [
        if (widget.flow.actionXp > 0) ...[
          Text(
            l10n.xpActionLine(widget.flow.actionXp),
            style: text.titleMedium?.copyWith(color: context.colors.fitness),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        Text(widget.card.reflection.of(lang), style: text.titleMedium),
        const SizedBox(height: AppSpacing.md),
        TextField(
          controller: _text,
          minLines: 4,
          maxLines: 8,
          maxLength: 1000,
          decoration: InputDecoration(
            hintText: l10n.reflectHint,
            border: const OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

class _DoneStep extends StatelessWidget {
  const _DoneStep({required this.flow});

  final CardFlowState flow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(flow.nextReviewAt!);
    return _StepPage(
      button: PrimaryButton(
        label: l10n.backToLearn,
        onPressed: () => context.pop(),
      ),
      children: [
        const SizedBox(height: AppSpacing.xl),
        Icon(Icons.task_alt, size: 64, color: context.colors.fitness),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.cardDoneTitle,
          textAlign: TextAlign.center,
          style: text.headlineSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          l10n.xpGained(flow.totalXp),
          textAlign: TextAlign.center,
          style: text.displaySmall?.copyWith(color: context.colors.study),
        ),
        const SizedBox(height: AppSpacing.md),
        if (flow.actionXp > 0)
          Text(l10n.xpActionLine(flow.actionXp), textAlign: TextAlign.center),
        if (flow.reflectionXp > 0)
          Text(
            l10n.xpReflectionLine(flow.reflectionXp),
            textAlign: TextAlign.center,
          ),
        if (flow.actionOutcome == AwardOutcome.awarded &&
            flow.reflectionXp == 0) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.xpNoReflection,
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        NoticeCard(
          text: l10n.nextReviewOn(date),
          color: context.colors.discipline,
          icon: Icons.event_repeat,
        ),
      ],
    );
  }
}

/// A card the user already finished: the idea, their reflection, reviews.
class _CompletedView extends StatelessWidget {
  const _CompletedView({required this.card, required this.progress});

  final KnowledgeCard card;
  final CardProgress progress;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final next = progress.nextReviewAt;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        _CardHeader(card: card),
        const SizedBox(height: AppSpacing.lg),
        NoticeCard(
          text: next == null
              ? l10n.reviewMastered
              : '${l10n.reviewSteps(progress.reviewStep)}\n'
                    '${l10n.nextReviewOn(MaterialLocalizations.of(context).formatMediumDate(next))}',
          color: next == null ? context.colors.mind : context.colors.discipline,
          icon: next == null ? Icons.workspace_premium : Icons.event_repeat,
        ),
        if (progress.reflection != null) ...[
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.yourReflection, style: text.titleSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(progress.reflection!, style: text.bodyLarge),
        ],
        const SizedBox(height: AppSpacing.lg),
        SourcesList(card: card),
      ],
    );
  }
}

/// Saves the card to the "Saved" list on the Learn tab, or removes it.
class _SaveButton extends ConsumerWidget {
  const _SaveButton({required this.cardId});

  final String cardId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final saved =
        ref.watch(savedCardsProvider).value?.contains(cardId) ?? false;
    return IconButton(
      tooltip: saved ? l10n.unsaveCard : l10n.saveCard,
      isSelected: saved,
      icon: const Icon(Icons.bookmark_border),
      selectedIcon: Icon(Icons.bookmark, color: context.colors.discipline),
      onPressed: () => ref.read(savedCardsProvider.notifier).toggle(cardId),
    );
  }
}
