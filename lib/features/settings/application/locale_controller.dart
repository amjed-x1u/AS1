import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// The languages Student System supports. The order here is the order shown
/// in settings.
const supportedAppLocales = [Locale('en'), Locale('ar')];

/// Holds the language the user picked in settings.
///
/// `null` means "follow the phone's language". In milestone 1 the choice is
/// kept in memory only, so it resets when the app restarts. Milestone 2 saves
/// it to the local database.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() => null;

  void setLocale(Locale? locale) => state = locale;
}

/// Screens read and change the language through this provider.
final localeControllerProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
