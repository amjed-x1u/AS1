import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../application/onboarding_draft.dart';
import '../domain/user_profile.dart';
import 'onboarding_layout.dart';
import 'profile_labels.dart';

/// Onboarding step 2: name, age, goals, fitness level and equipment.
///
/// Only the age is required, because the app is for ages 16 and over.
class ProfileSetupScreen extends ConsumerWidget {
  const ProfileSetupScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final draft = ref.watch(onboardingDraftProvider);
    final edit = ref.read(onboardingDraftProvider.notifier);

    return OnboardingLayout(
      title: l10n.profileTitle,
      buttonLabel: l10n.continueButton,
      onButtonPressed: draft.canContinueFromProfile
          ? () => context.push(AppRoutes.onboardingSafety)
          : null,
      children: [
        TextFormField(
          initialValue: draft.displayName,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            labelText: l10n.profileNameLabel,
            border: const OutlineInputBorder(),
          ),
          onChanged: edit.setName,
        ),
        SectionLabel(l10n.profileAgeLabel),
        _Chips(
          children: [
            ChoiceChip(
              label: Text(l10n.ageUnder16),
              selected: draft.isUnder16,
              onSelected: (_) => edit.chooseUnder16(),
            ),
            for (final range in AgeRange.values)
              ChoiceChip(
                label: Text(range.label(l10n)),
                selected: draft.ageRange == range,
                onSelected: (_) => edit.chooseAge(range),
              ),
          ],
        ),
        if (draft.isUnder16) ...[
          const SizedBox(height: AppSpacing.md),
          NoticeCard(
            text: l10n.under16Notice,
            color: context.colors.discipline,
          ),
        ] else ...[
          SectionLabel(l10n.profileGoalsLabel),
          _Chips(
            children: [
              for (final goal in Goal.values)
                FilterChip(
                  label: Text(goal.label(l10n)),
                  selected: draft.goals.contains(goal),
                  onSelected: (_) => edit.toggleGoal(goal),
                ),
            ],
          ),
          SectionLabel(l10n.profileFitnessLabel),
          _Chips(
            children: [
              for (final level in FitnessLevel.values)
                ChoiceChip(
                  label: Text(level.label(l10n)),
                  selected: draft.fitnessLevel == level,
                  onSelected: (_) => edit.setFitnessLevel(level),
                ),
            ],
          ),
          SectionLabel(l10n.profileEquipmentLabel),
          _Chips(
            children: [
              for (final item in Equipment.values)
                FilterChip(
                  label: Text(item.label(l10n)),
                  selected: draft.equipment.contains(item),
                  onSelected: (_) => edit.toggleEquipment(item),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.sm,
    runSpacing: AppSpacing.sm,
    children: children,
  );
}
