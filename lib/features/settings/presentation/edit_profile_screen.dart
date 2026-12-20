import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/notice_card.dart';
import '../../../core/widgets/primary_button.dart';
import '../../onboarding/application/profile_controller.dart';
import '../../onboarding/domain/user_profile.dart';
import '../../onboarding/presentation/onboarding_layout.dart';
import '../../onboarding/presentation/profile_labels.dart';

/// Change name, goals, fitness level, equipment and the exercise caution
/// after onboarding. Workout suggestions and quests follow the new answers.
class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  UserProfile? _draft;
  late final TextEditingController _name;

  @override
  void initState() {
    super.initState();
    _draft = ref.read(profileControllerProvider).value;
    _name = TextEditingController(text: _draft?.displayName ?? '');
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _update(UserProfile Function(UserProfile p) change) =>
      setState(() => _draft = change(_draft!));

  Set<T> _toggle<T>(Set<T> set, T item) =>
      set.contains(item) ? ({...set}..remove(item)) : {...set, item};

  Future<void> _save() async {
    final name = _name.text.trim();
    final equipment = _draft!.equipment.isEmpty
        ? const {Equipment.none}
        : _draft!.equipment;
    await ref
        .read(profileControllerProvider.notifier)
        .save(
          _draft!.copyWith(
            displayName: () => name.isEmpty ? null : name,
            equipment: equipment,
          ),
        );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).profileSaved)),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final draft = _draft;
    if (draft == null) return const Scaffold();

    Widget chips(List<Widget> children) => Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: children,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  TextField(
                    controller: _name,
                    maxLength: 40,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l10n.profileNameLabel,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  SectionLabel(l10n.profileGoalsLabel),
                  chips([
                    for (final goal in Goal.values)
                      FilterChip(
                        label: Text(goal.label(l10n)),
                        selected: draft.goals.contains(goal),
                        onSelected: (_) => _update(
                          (p) => p.copyWith(goals: _toggle(p.goals, goal)),
                        ),
                      ),
                  ]),
                  SectionLabel(l10n.profileFitnessLabel),
                  chips([
                    for (final level in FitnessLevel.values)
                      ChoiceChip(
                        label: Text(level.label(l10n)),
                        selected: draft.fitnessLevel == level,
                        onSelected: (_) =>
                            _update((p) => p.copyWith(fitnessLevel: level)),
                      ),
                  ]),
                  SectionLabel(l10n.profileEquipmentLabel),
                  chips([
                    for (final item in Equipment.values)
                      FilterChip(
                        label: Text(item.label(l10n)),
                        selected: draft.equipment.contains(item),
                        onSelected: (_) => _update(
                          (p) =>
                              p.copyWith(equipment: _toggle(p.equipment, item)),
                        ),
                      ),
                  ]),
                  const SizedBox(height: AppSpacing.lg),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l10n.cautionSwitch),
                    subtitle: Text(l10n.cautionSwitchBody),
                    value: draft.exerciseRestricted,
                    onChanged: (v) =>
                        _update((p) => p.copyWith(exerciseRestricted: v)),
                  ),
                  if (draft.exerciseRestricted) ...[
                    const SizedBox(height: AppSpacing.sm),
                    NoticeCard(
                      text: l10n.safetyRestrictedNotice,
                      color: context.colors.discipline,
                      icon: Icons.health_and_safety_outlined,
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: PrimaryButton(label: l10n.save, onPressed: _save),
            ),
          ],
        ),
      ),
    );
  }
}
