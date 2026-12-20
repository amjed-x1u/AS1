import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../application/onboarding_draft.dart';
import '../application/profile_controller.dart';
import 'onboarding_layout.dart';

/// Onboarding step 3: a short exercise readiness check.
///
/// The questions are a simplified version of common pre-exercise screening.
/// A "yes" does not block the app; it limits workouts to gentle activity and
/// suggests talking to a professional. It is not a diagnosis.
class SafetyCheckScreen extends ConsumerStatefulWidget {
  const SafetyCheckScreen({super.key});

  @override
  ConsumerState<SafetyCheckScreen> createState() => _SafetyCheckScreenState();
}

class _SafetyCheckScreenState extends ConsumerState<SafetyCheckScreen> {
  bool _saving = false;

  Future<void> _finish() async {
    setState(() => _saving = true);
    final profile = ref.read(onboardingDraftProvider).toProfile(DateTime.now());
    // Saving the profile makes the router leave onboarding by itself.
    await ref.read(profileControllerProvider.notifier).save(profile);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingDraftProvider);
    final edit = ref.read(onboardingDraftProvider.notifier);

    return OnboardingLayout(
      title: l10n.safetyTitle,
      buttonLabel: l10n.finish,
      onButtonPressed: draft.safetyAnswered && !_saving ? _finish : null,
      children: [
        Text(l10n.safetyIntro, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        _YesNoQuestion(
          question: l10n.safetyQuestionDoctor,
          answer: draft.doctorAdvisedAgainst,
          onAnswer: edit.answerDoctor,
        ),
        const SizedBox(height: AppSpacing.md),
        _YesNoQuestion(
          question: l10n.safetyQuestionSymptoms,
          answer: draft.hasSymptoms,
          onAnswer: edit.answerSymptoms,
        ),
        if (draft.exerciseRestricted) ...[
          const SizedBox(height: AppSpacing.md),
          NoticeCard(
            text: l10n.safetyRestrictedNotice,
            color: context.colors.discipline,
            icon: Icons.health_and_safety_outlined,
          ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Text(
          l10n.notMedicalAdvice,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    );
  }
}

class _YesNoQuestion extends StatelessWidget {
  const _YesNoQuestion({
    required this.question,
    required this.answer,
    required this.onAnswer,
  });

  final String question;
  final bool? answer;
  final ValueChanged<bool> onAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(question, style: Theme.of(context).textTheme.bodyLarge),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ChoiceChip(
                  label: Text(l10n.yes),
                  selected: answer == true,
                  onSelected: (_) => onAnswer(true),
                ),
                ChoiceChip(
                  label: Text(l10n.no),
                  selected: answer == false,
                  onSelected: (_) => onAnswer(false),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
