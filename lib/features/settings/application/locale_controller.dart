import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/settings_repository.dart';

/// The languages Student System supports. The order here is the order shown
/// in settings.
const supportedAppLocales = [Locale('en'), Locale('ar')];

/// Holds the language the user picked, and saves it so it survives restarts.
///
/// `null` means "follow the phone's language". It is an [AsyncNotifier]
/// because reading the saved value from the database takes a moment.
class LocaleController extends AsyncNotifier<Locale?> {
  static const _key = 'locale';

  @override
  Future<Locale?> build() async {
    final code = await ref.read(settingsRepositoryProvider).read(_key);
    return code == null ? null : Locale(code);
  }

  Future<void> setLocale(Locale? locale) async {
    state = AsyncData(locale); // update the screen right away
    await ref
        .read(settingsRepositoryProvider)
        .write(_key, locale?.languageCode);
  }
}

final localeControllerProvider =
    AsyncNotifierProvider<LocaleController, Locale?>(LocaleController.new);
