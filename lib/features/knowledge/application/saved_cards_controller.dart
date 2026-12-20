import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/data/settings_repository.dart';

/// The Knowledge Cards the user saved to find again, as card ids.
///
/// Stored as one setting (ids joined by commas), so it is part of backups
/// and of "Reset all data" without a new table.
class SavedCardsController extends AsyncNotifier<Set<String>> {
  static const key = 'savedCards';

  @override
  Future<Set<String>> build() async {
    final raw = await ref.read(settingsRepositoryProvider).read(key);
    return {
      for (final id in (raw ?? '').split(','))
        if (id.trim().isNotEmpty) id.trim(),
    };
  }

  Future<void> toggle(String cardId) async {
    final current = {...?state.value};
    if (!current.remove(cardId)) current.add(cardId);
    state = AsyncData(current); // update the screen right away
    final sorted = current.toList()..sort();
    await ref
        .read(settingsRepositoryProvider)
        .write(key, sorted.isEmpty ? null : sorted.join(','));
  }
}

final savedCardsProvider =
    AsyncNotifierProvider<SavedCardsController, Set<String>>(
      SavedCardsController.new,
    );
