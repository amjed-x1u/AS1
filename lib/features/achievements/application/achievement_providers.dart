import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../knowledge/application/knowledge_providers.dart';
import '../../progression/application/progression_service.dart';
import '../domain/achievement.dart';

/// Every achievement with its progress. `null` while data is still loading,
/// so a fresh start is never mistaken for "just unlocked".
final achievementsProvider = Provider<List<AchievementProgress>?>((ref) {
  final events = ref.watch(xpEventsProvider);
  final cards = ref.watch(cardProgressProvider);
  if (!events.hasValue || !cards.hasValue) return null;
  return Achievements.evaluate(events: events.value!, cards: cards.value!);
});
