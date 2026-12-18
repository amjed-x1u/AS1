import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/generated/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/locale_controller.dart';

/// Settings. In milestone 1 it only changes the app's language.
///
/// It is a [ConsumerWidget], so it can read and change Riverpod providers
/// through `ref`.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(localeControllerProvider);
    final controller = ref.read(localeControllerProvider.notifier);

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
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Text(
                l10n.settingsLanguage,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final (locale, label) in options)
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(label),
                selected: selected == locale,
                selectedColor: AppColors.textPrimary,
                trailing: selected == locale
                    ? const Icon(Icons.check, color: AppColors.study)
                    : null,
                onTap: () => controller.setLocale(locale),
              ),
          ],
        ),
      ),
    );
  }
}
