import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/achievements/presentation/achievement_widgets.dart';
import '../core/l10n/generated/app_localizations.dart';
import '../core/theme/app_palette.dart';
import '../core/theme/app_theme.dart';
import '../features/onboarding/application/profile_controller.dart';
import '../features/settings/application/locale_controller.dart';
import '../features/settings/application/theme_controller.dart';
import 'router.dart';

/// The root widget: connects the theme, the languages and the router.
///
/// At start-up it first loads the saved language and profile from the local
/// database. Until both are ready it shows a plain dark screen, so the user
/// never sees the wrong language or a flash of onboarding.
class StudentSystemApp extends ConsumerWidget {
  const StudentSystemApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeControllerProvider);
    final profile = ref.watch(profileControllerProvider);

    final error = locale.error ?? profile.error;
    if (error != null) return _StartupMessage(error: error);
    if (!locale.hasValue || !profile.hasValue) return const _StartupMessage();

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // While the saved choice loads, stay dark (the default).
      themeMode: ref.watch(themeControllerProvider).value ?? ThemeMode.dark,
      locale: locale.value,
      supportedLocales: supportedAppLocales,
      // Our own texts plus Flutter's built-in ones (date pickers, back
      // button labels...) in English and Arabic.
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: ref.watch(routerProvider),
      // Lets an "achievement unlocked" message appear on any screen.
      builder: (context, child) =>
          AchievementListener(child: child ?? const SizedBox()),
    );
  }
}

/// Shown while loading, or if the saved data cannot be opened.
class _StartupMessage extends StatelessWidget {
  const _StartupMessage({this.error});

  final Object? error;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: error == null
              ? const CircularProgressIndicator()
              : Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Student System could not open its saved data.\n\n$error',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: context.colors.textPrimary),
                  ),
                ),
        ),
      ),
    );
  }
}
