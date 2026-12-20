import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../../../core/widgets/primary_button.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../application/habit_providers.dart';
import '../data/habit_repository.dart';
import '../domain/habit.dart';

/// On Today: the user's habits with a tick box each, and a way to add more.
class HabitsSection extends ConsumerWidget {
  const HabitsSection({super.key});

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    HabitStatus status,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final outcome = await ref
        .read(habitTickerProvider)
        .setDone(status.habit.id, done: !status.doneToday);
    final message = switch (outcome) {
      AwardOutcome.awarded => l10n.habitXp(XpRules.habitXp),
      AwardOutcome.dailyLimitReached => l10n.habitLimit,
      _ => null,
    };
    if (message != null) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final statuses = ref.watch(habitStatusesProvider);
    final canAdd = statuses.length < Habit.maxHabits;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.habitsTitle, style: text.titleMedium)),
            if (canAdd)
              TextButton.icon(
                onPressed: () => showHabitEditor(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.habitAdd),
              ),
          ],
        ),
        if (statuses.isEmpty)
          Text(
            l10n.habitsEmpty,
            style: text.bodyMedium?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
        for (final s in statuses)
          Card(
            // The tick box and the Edit button sit side by side, not one
            // inside the other, so screen readers announce two separate
            // controls and Edit never ticks the habit.
            child: Row(
              children: [
                Expanded(
                  child: CheckboxListTile(
                    value: s.doneToday,
                    onChanged: (_) => _toggle(context, ref, s),
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: context.colors.discipline,
                    title: Text(s.habit.name),
                    subtitle: Text(l10n.habitDays(s.daysThisWeek)),
                  ),
                ),
                IconButton(
                  tooltip: l10n.habitEdit,
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => showHabitEditor(context, habit: s.habit),
                ),
                const SizedBox(width: AppSpacing.xs),
              ],
            ),
          ),
        if (!canAdd)
          Text(
            l10n.habitsMax,
            style: text.bodySmall?.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
      ],
    );
  }
}

/// Opens a sheet to add a habit, or to rename or delete [habit].
Future<void> showHabitEditor(BuildContext context, {Habit? habit}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useRootNavigator: true,
    builder: (_) => _HabitEditor(habit: habit),
  );
}

class _HabitEditor extends ConsumerStatefulWidget {
  const _HabitEditor({this.habit});

  final Habit? habit;

  @override
  ConsumerState<_HabitEditor> createState() => _HabitEditorState();
}

class _HabitEditorState extends ConsumerState<_HabitEditor> {
  late final _name = TextEditingController(text: widget.habit?.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(habitRepositoryProvider);
    final existing = widget.habit;
    if (existing == null) {
      await repo.addHabit(_name.text, ref.read(clockProvider)());
    } else {
      await repo.renameHabit(existing.id, _name.text);
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.habitDeleteTitle(widget.habit!.name)),
        content: Text(l10n.habitDeleteBody),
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
    await ref.read(habitRepositoryProvider).deleteHabit(widget.habit!.id);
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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.habit == null ? l10n.habitAdd : l10n.habitEdit,
            style: text.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _name,
            autofocus: widget.habit == null,
            maxLength: Habit.maxNameLength,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.habitNameLabel,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(
            label: l10n.save,
            onPressed: _name.text.trim().isEmpty ? null : _save,
          ),
          if (widget.habit != null)
            Center(
              child: TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.habitDelete),
              ),
            ),
        ],
      ),
    );
  }
}
