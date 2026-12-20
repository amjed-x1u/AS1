import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/primary_button.dart';
import '../data/study_repository.dart';
import '../domain/study.dart';

/// Opens a sheet to add a subject, or to edit [subject] when given.
Future<void> showSubjectEditor(BuildContext context, {Subject? subject}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // lets the sheet move up above the keyboard
    useRootNavigator: true, // covers the tab bar too
    builder: (_) => _SubjectEditor(subject: subject),
  );
}

class _SubjectEditor extends ConsumerStatefulWidget {
  const _SubjectEditor({this.subject});

  final Subject? subject;

  @override
  ConsumerState<_SubjectEditor> createState() => _SubjectEditorState();
}

class _SubjectEditorState extends ConsumerState<_SubjectEditor> {
  late final _name = TextEditingController(text: widget.subject?.name);
  late int _color = widget.subject?.colorIndex ?? 0;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final repo = ref.read(studyRepositoryProvider);
    final existing = widget.subject;
    if (existing == null) {
      await repo.addSubject(_name.text, _color);
    } else {
      await repo.updateSubject(
        Subject(id: existing.id, name: _name.text, colorIndex: _color),
      );
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteSubjectTitle(widget.subject!.name)),
        content: Text(l10n.deleteSubjectBody),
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
    await ref.read(studyRepositoryProvider).deleteSubject(widget.subject!.id);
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
        // Keep the sheet above the on-screen keyboard.
        AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.subject == null ? l10n.addSubject : l10n.editSubject,
            style: text.titleLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _name,
            autofocus: widget.subject == null,
            maxLength: 40,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.subjectNameLabel,
              border: const OutlineInputBorder(),
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.subjectColorLabel, style: text.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (var i = 0; i < context.colors.subjectPalette.length; i++)
                Semantics(
                  selected: i == _color,
                  button: true,
                  label: '${l10n.subjectColorLabel} ${i + 1}',
                  child: InkResponse(
                    onTap: () => setState(() => _color = i),
                    radius: 28,
                    child: Container(
                      width: AppSpacing.minTouchTarget,
                      height: AppSpacing.minTouchTarget,
                      alignment: Alignment.center,
                      child: CircleAvatar(
                        radius: 16,
                        backgroundColor: context.colors.subject(i),
                        child: i == _color
                            ? Icon(
                                Icons.check,
                                size: 18,
                                color: context.colors.background,
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: l10n.save,
            onPressed: _name.text.trim().isEmpty ? null : _save,
          ),
          if (widget.subject != null)
            Center(
              child: TextButton.icon(
                onPressed: _delete,
                style: TextButton.styleFrom(
                  foregroundColor: context.colors.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.deleteSubject),
              ),
            ),
        ],
      ),
    );
  }
}
