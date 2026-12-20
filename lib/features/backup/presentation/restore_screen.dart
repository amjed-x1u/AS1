import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/primary_button.dart';
import '../../onboarding/application/profile_controller.dart';
import '../data/backup_service.dart';

/// Paste a backup and replace this device's data with it (asks first).
class RestoreScreen extends ConsumerStatefulWidget {
  const RestoreScreen({super.key});

  @override
  ConsumerState<RestoreScreen> createState() => _RestoreScreenState();
}

class _RestoreScreenState extends ConsumerState<RestoreScreen> {
  final _text = TextEditingController();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.backupConfirmTitle),
        content: Text(l10n.backupConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: context.colors.error),
            child: Text(l10n.backupReplace),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(backupServiceProvider).restore(_text.text);
    } on BackupException catch (e) {
      setState(() {
        _busy = false;
        _error = switch (e.error) {
          BackupError.notABackup => l10n.backupErrorNotBackup,
          BackupError.tooNew => l10n.backupErrorTooNew,
        };
      });
      return;
    }
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    await ref.read(profileControllerProvider.notifier).reload();
    messenger.showSnackBar(SnackBar(content: Text(l10n.backupRestored)));
    router.go(AppRoutes.today);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.backupRestore)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(l10n.backupRestoreBody, style: text.bodyLarge),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: _text,
                    minLines: 6,
                    maxLines: 10,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: l10n.backupPasteLabel,
                      border: const OutlineInputBorder(),
                      errorText: _error,
                      errorMaxLines: 3,
                    ),
                    onChanged: (_) => setState(() => _error = null),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: PrimaryButton(
                label: l10n.backupRestoreButton,
                onPressed: _text.text.trim().isEmpty || _busy ? null : _restore,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
