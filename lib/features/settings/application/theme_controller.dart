import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../data/settings_repository.dart';

/// Holds the theme the user picked (dark, light or same as the device) and
/// saves it so it survives restarts. Dark is the default, as in the plan.
class ThemeController extends AsyncNotifier<ThemeMode> {
  static const _key = 'themeMode';

  @override
  Future<ThemeMode> build() async {
    final saved = await ref.read(settingsRepositoryProvider).read(_key);
    return ThemeMode.values.asNameMap()[saved] ?? ThemeMode.dark;
  }

  Future<void> setMode(ThemeMode mode) async {
    state = AsyncData(mode); // update the screen right away
    await ref
        .read(settingsRepositoryProvider)
        .write(_key, mode == ThemeMode.dark ? null : mode.name);
  }
}

final themeControllerProvider =
    AsyncNotifierProvider<ThemeController, ThemeMode>(ThemeController.new);
