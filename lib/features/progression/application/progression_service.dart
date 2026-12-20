import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../data/xp_repository.dart';
import '../domain/progression.dart';
import '../domain/xp_rules.dart';

/// The only way the app gives XP.
///
/// Features (study, workouts, Knowledge Cards) build an [XpClaim] with
/// [XpRules] and pass it here. This service applies the daily limits and the
/// "once per activity" rule before anything is written.
class ProgressionService {
  ProgressionService(this._repo, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  final XpRepository _repo;
  final DateTime Function() _now;

  /// [claim] is `null` when [XpRules] decided the activity does not count
  /// (for example a 5-minute focus session).
  Future<AwardOutcome> award(XpClaim? claim) async {
    if (claim == null) return AwardOutcome.notEligible;
    final now = _now();

    final limit = XpRules.dailyLimits[claim.source];
    if (limit != null) {
      final startOfDay = DateTime(now.year, now.month, now.day);
      final endOfDay = DateTime(now.year, now.month, now.day + 1);
      final today = await _repo.countBetween(
        claim.source,
        startOfDay,
        endOfDay,
      );
      if (today >= limit) return AwardOutcome.dailyLimitReached;
    }

    final added = await _repo.addIfNew(
      XpEvent(
        source: claim.source,
        sourceId: claim.sourceId,
        amount: claim.amount,
        attribute: claim.attribute,
        createdAt: now,
      ),
    );
    return added ? AwardOutcome.awarded : AwardOutcome.alreadyRewarded;
  }
}

final progressionServiceProvider = Provider<ProgressionService>(
  (ref) => ProgressionService(
    ref.watch(xpRepositoryProvider),
    clock: ref.watch(clockProvider),
  ),
);

/// Every reward ever given (the ledger), updated live.
final xpEventsProvider = StreamProvider<List<XpEvent>>(
  (ref) => ref.watch(xpRepositoryProvider).watchAll(),
);

/// Level, attributes and active days, updated live whenever XP is awarded.
final progressionSummaryProvider = Provider<AsyncValue<ProgressionSummary>>(
  (ref) => ref.watch(xpEventsProvider).whenData(ProgressionSummary.fromEvents),
);
