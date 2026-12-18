import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/l10n/generated/app_localizations.dart';
import '../core/theme/app_theme.dart';
import '../features/settings/application/locale_controller.dart';
import 'router.dart';

/// The root widget: connects the theme, the languages and the router.
///
/// When [locale] changes, Flutter rebuilds the app in the new language. For
/// Arabic it also flips the whole layout to right-to-left automatically.
class StudentSystemApp extends ConsumerWidget {
  const StudentSystemApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      themeMode: ThemeMode.dark,
      locale: ref.watch(localeControllerProvider),
      supportedLocales: supportedAppLocales,
      // Our own texts plus Flutter's built-in ones (date pickers, back
      // button labels...) in English and Arabic.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
    );
  }
}
