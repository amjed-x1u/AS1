import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../backup/data/backup_service.dart';
import '../../onboarding/application/profile_controller.dart';
import '../../onboarding/presentation/profile_labels.dart';
import '../application/locale_controller.dart';

/// Settings: language, profile summary, privacy and "Reset all data".
///
/// It is a [ConsumerWidget], so it can read and change Riverpod providers
/// through `ref`.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(localeControllerProvider).value;
    final profile = ref.watch(profileControllerProvider).value;
    final localeController = ref.read(localeControllerProvider.notifier);

    // Each option: the language (null = follow the phone) and its name.
    final options = <(Locale?, String)>[
      (null, l10n.languageSystem),
      (const Locale('en'), l10n.languageEnglish),
      (const Locale('ar'), l10n.languageArabic),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ListView(
          children: [
            _Heading(l10n.settingsLanguage),
            for (final (locale, label) in options)
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(label),
                selected: selected == locale,
                selectedColor: AppColors.textPrimary,
                trailing: selected == locale
                    ? const Icon(Icons.check, color: AppColors.study)
                    : null,
                onTap: () => localeController.setLocale(locale),
              ),
            if (profile != null) ...[
              _Heading(l10n.settingsProfile),
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(profile.displayName ?? l10n.noName),
                subtitle: Text(
                  '${profile.ageRange.label(l10n)} · '
                  '${profile.fitnessLevel.label(l10n)}',
                ),
                trailing: const Icon(Icons.edit_outlined),
                onTap: () => context.push(AppRoutes.editProfile),
              ),
            ],
            _Heading(l10n.settingsBackup),
            ListTile(
              leading: const Icon(Icons.copy_all_outlined),
              title: Text(l10n.backupCopy),
              subtitle: Text(l10n.backupCopyHint),
              onTap: () => _copyBackup(context, ref),
            ),
            ListTile(
              leading: const Icon(Icons.settings_backup_restore),
              title: Text(l10n.backupRestore),
              subtitle: Text(l10n.backupRestoreHint),
              onTap: () => context.push(AppRoutes.restore),
            ),
            _Heading(l10n.settingsPrivacy),
            ListTile(
              leading: const Icon(Icons.lock_outline),
              title: Text(l10n.privacyLocal),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: AppColors.error),
              title: Text(
                l10n.resetData,
                style: const TextStyle(color: AppColors.error),
              ),
              onTap: () => _confirmReset(context, ref),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyBackup(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final text = await ref.read(backupServiceProvider).export();
    var message = l10n.backupCopied;
    try {
      await Clipboard.setData(ClipboardData(text: text));
    } on PlatformException {
      // Some browsers refuse clipboard access.
      message = l10n.backupCopyFailed;
    }
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.resetConfirmTitle),
        content: Text(l10n.resetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      // With no profile left, the router sends the user back to onboarding.
      await ref.read(profileControllerProvider.notifier).resetAllData();
    }
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.md,
      AppSpacing.lg,
      AppSpacing.md,
      AppSpacing.sm,
    ),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}
