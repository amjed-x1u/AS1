import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../knowledge/application/knowledge_providers.dart';
import '../../onboarding/application/profile_controller.dart';
import '../../progression/application/progression_service.dart';
import '../../progression/data/xp_repository.dart';
import '../../progression/domain/progression.dart';
import '../../progression/domain/xp_rules.dart';
import '../domain/quest.dart';

/// Every reward given today (local time), updated live.
final todayXpEventsProvider = Provider<List<XpEvent>>((ref) {
  final now = ref.watch(nowProvider);
  final all = ref.watch(_allEventsProvider).value ?? const [];
  final today = XpRules.dayKey(now);
  return [
    for (final e in all)
      if (XpRules.dayKey(e.createdAt) == today) e,
  ];
});

final _allEventsProvider = StreamProvider<List<XpEvent>>(
  (ref) => ref.watch(xpRepositoryProvider).watchAll(),
);

class QuestStatus {
  const QuestStatus({
    required this.quest,
    required this.done,
    required this.claimed,
  });

  final Quest quest;
  final bool done;
  final bool claimed;
}

/// Today's quests and whether each is done and claimed.
final todayQuestsProvider = Provider<List<QuestStatus>>((ref) {
  final profile = ref.watch(profileControllerProvider).value;
  if (profile == null) return const [];
  final cards = ref.watch(knowledgeCardsProvider).value ?? const [];
  final progress = ref.watch(cardProgressProvider).value ?? const {};
  final events = ref.watch(todayXpEventsProvider);
  final now = ref.watch(nowProvider);
  final quests = QuestPlanner.forToday(
    profile: profile,
    hasNewCards: cards.any((c) => !progress.containsKey(c.id)),
  );
  return [
    for (final q in quests)
      QuestStatus(
        quest: q,
        done: q.isDoneBy(events),
        claimed: q.isClaimedBy(events, now),
      ),
  ];
});

/// Gives a finished quest's bonus. Each quest pays once a day, and at most
/// three quest bonuses a day count (see [XpRules.dailyLimits]).
/// Does nothing (not eligible) when the quest is not done yet.
Future<AwardOutcome> claimQuest(Ref ref, Quest quest) async {
  final status = ref
      .read(todayQuestsProvider)
      .where((s) => s.quest == quest)
      .firstOrNull;
  if (status == null || !status.done) return AwardOutcome.notEligible;
  final now = ref.read(clockProvider)();
  return ref
      .read(progressionServiceProvider)
      .award(
        XpRules.dailyQuest(
          questId: quest.id,
          day: now,
          attribute: quest.attribute,
        ),
      );
}

/// Lets screens claim through a provider, so tests can use the same path.
final questClaimerProvider = Provider<Future<AwardOutcome> Function(Quest)>(
  (ref) =>
      (quest) => claimQuest(ref, quest),
);
