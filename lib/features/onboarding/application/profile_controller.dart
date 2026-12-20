import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../knowledge/application/saved_cards_controller.dart';
import '../../settings/application/locale_controller.dart';
import '../../settings/application/theme_controller.dart';
import '../../settings/data/settings_repository.dart';
import '../data/profile_repository.dart';
import '../domain/user_profile.dart';
import 'onboarding_draft.dart';

/// The saved profile, or `null` when the user has not finished onboarding.
///
/// The router watches this: no profile means "show onboarding".
class ProfileController extends AsyncNotifier<UserProfile?> {
  @override
  Future<UserProfile?> build() => ref.read(profileRepositoryProvider).load();

  Future<void> save(UserProfile profile) async {
    await ref.read(profileRepositoryProvider).save(profile);
    state = AsyncData(profile);
  }

  /// Reads the profile and language again, after a backup was restored.
  Future<void> reload() async {
    _forgetSettings();
    state = AsyncData(await ref.read(profileRepositoryProvider).load());
  }

  /// Deletes the profile and every setting, then starts over at onboarding.
  Future<void> resetAllData() async {
    await ref.read(settingsRepositoryProvider).resetAllData();
    _forgetSettings();
    state = const AsyncData(null);
  }

  /// Settings held in memory are read again from the database.
  void _forgetSettings() {
    ref.invalidate(localeControllerProvider);
    ref.invalidate(themeControllerProvider);
    ref.invalidate(savedCardsProvider);
    ref.invalidate(onboardingDraftProvider);
  }
}

final profileControllerProvider =
    AsyncNotifierProvider<ProfileController, UserProfile?>(
      ProfileController.new,
    );
