import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/primary_button.dart';
import '../../onboarding/presentation/onboarding_layout.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../application/check_in_providers.dart';
import '../domain/check_in.dart';
import 'check_in_widgets.dart';

/// The daily check-in: three quick answers and an optional note.
/// Opening it again the same day edits today's answers.
class CheckInScreen extends ConsumerStatefulWidget {
  const CheckInScreen({super.key});

  @override
  ConsumerState<CheckInScreen> createState() => _CheckInScreenState();
}

class _CheckInScreenState extends ConsumerState<CheckInScreen> {
  int? _mood;
  int? _energy;
  int? _sleep;
  final _note = TextEditingController();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final today = ref.read(todayCheckInProvider);
    if (today != null) {
      _mood = today.mood;
      _energy = today.energy;
      _sleep = today.sleep;
      _note.text = today.note ?? '';
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  bool get _complete => _mood != null && _energy != null && _sleep != null;

  Future<void> _save() async {
    setState(() => _saving = true);
    final outcome = await ref
        .read(checkInSaverProvider)
        .save(mood: _mood!, energy: _energy!, sleep: _sleep!, note: _note.text);
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          outcome == AwardOutcome.awarded
              ? l10n.checkInSavedXp(XpRules.checkInXp)
              : l10n.checkInUpdated,
        ),
      ),
    );
    context.pop();
  }

  Widget _scale(String label, int? value, ValueChanged<int> onChanged) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionLabel(label),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (var s = CheckIn.minScore; s <= CheckIn.maxScore; s++)
              ChoiceChip(
                label: Text(scoreLabel(l10n, s)),
                selected: value == s,
                onSelected: (_) => onChanged(s),
              ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkInTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(l10n.checkInPrompt, style: text.titleMedium),
                  _scale(
                    l10n.checkInMood,
                    _mood,
                    (v) => setState(() => _mood = v),
                  ),
                  _scale(
                    l10n.checkInEnergy,
                    _energy,
                    (v) => setState(() => _energy = v),
                  ),
                  _scale(
                    l10n.checkInSleep,
                    _sleep,
                    (v) => setState(() => _sleep = v),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  TextField(
                    controller: _note,
                    minLines: 2,
                    maxLines: 4,
                    maxLength: 300,
                    decoration: InputDecoration(
                      labelText: l10n.checkInNoteHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  Text(
                    l10n.checkInPrivacy,
                    style: text.bodySmall?.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: PrimaryButton(
                label: l10n.checkInSave,
                onPressed: _complete && !_saving ? _save : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
