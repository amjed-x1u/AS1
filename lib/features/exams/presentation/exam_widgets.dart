import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/time/clock.dart';
import '../application/exam_providers.dart';
import '../data/exam_repository.dart';
import '../domain/exam.dart';

/// "Exams" on the Study tab: a countdown for each upcoming exam.
class ExamsSection extends ConsumerWidget {
  const ExamsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final exams = ref.watch(upcomingExamsProvider);
    final now = ref.watch(nowProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: Text(l10n.examsTitle, style: text.titleMedium)),
            TextButton.icon(
              onPressed: () => showExamEditor(context),
              icon: const Icon(Icons.add),
              label: Text(l10n.addExam),
            ),
          ],
        ),
        if (exams.isEmpty)
          Text(l10n.examsEmpty, style: text.bodyMedium)
        else
          for (final exam in exams)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _ExamTile(exam: exam, daysLeft: exam.daysLeft(now)),
            ),
      ],
    );
  }
}

class _ExamTile extends ConsumerWidget {
  const _ExamTile({required this.exam, required this.daysLeft});

  final Exam exam;
  final int daysLeft;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    // Amber in the last week, so a close exam stands out without alarm.
    final color = daysLeft <= 7
        ? context.colors.discipline
        : context.colors.study;
    final countdown = switch (daysLeft) {
      0 => l10n.examToday,
      1 => l10n.examTomorrow,
      _ => l10n.examInDays(daysLeft),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.md,
          AppSpacing.sm,
          AppSpacing.xs,
          AppSpacing.sm,
        ),
        child: Row(
          children: [
            Icon(Icons.event_note_outlined, color: color),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(exam.name, style: text.titleMedium),
                  Text(
                    dates.formatMediumDate(exam.day),
                    style: text.bodyMedium,
                  ),
                ],
              ),
            ),
            Text(countdown, style: text.titleMedium?.copyWith(color: color)),
            IconButton(
              tooltip: l10n.deleteExam,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _confirmDelete(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteExamTitle(exam.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(examRepositoryProvider).delete(exam.id);
  }
}

/// Opens the sheet to add an exam.
Future<void> showExamEditor(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  builder: (_) => const _ExamEditor(),
);

class _ExamEditor extends ConsumerStatefulWidget {
  const _ExamEditor();

  @override
  ConsumerState<_ExamEditor> createState() => _ExamEditorState();
}

class _ExamEditorState extends ConsumerState<_ExamEditor> {
  final _name = TextEditingController();
  late DateTime _day;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final now = ref.read(clockProvider)();
    _day = DateTime(now.year, now.month, now.day + 14); // a common lead time
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final now = ref.read(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: today,
      lastDate: DateTime(today.year + 2, today.month, today.day),
    );
    if (picked != null) setState(() => _day = picked);
  }

  Future<void> _save() async {
    if (_saving) return; // a second tap while saving adds nothing
    setState(() => _saving = true);
    await ref.read(examRepositoryProvider).add(_name.text, _day);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dates = MaterialLocalizations.of(context);
    final canSave = _name.text.trim().isNotEmpty && !_saving;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.md,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.addExam, style: text.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 60,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.examName),
            onChanged: (_) => setState(() {}),
          ),
          Row(
            children: [
              const Icon(Icons.event),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(dates.formatFullDate(_day), style: text.bodyLarge),
              ),
              TextButton(onPressed: _pickDay, child: Text(l10n.changeDate)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton(
            onPressed: canSave ? _save : null,
            child: Text(l10n.save),
          ),
        ],
      ),
    );
  }
}
