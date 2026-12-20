import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/progression.dart';
import '../domain/xp_rules.dart';

/// Reads and writes the XP ledger.
abstract interface class XpRepository {
  /// Adds the event. Returns false if this exact activity is already there.
  Future<bool> addIfNew(XpEvent event);

  /// How many rewards of [source] were given between [from] and [to].
  Future<int> countBetween(XpSource source, DateTime from, DateTime to);

  Future<List<XpEvent>> all();

  /// Emits the full ledger now and again after every change.
  Stream<List<XpEvent>> watchAll();
}

class DriftXpRepository implements XpRepository {
  DriftXpRepository(this._db);

  final AppDatabase _db;

  @override
  Future<bool> addIfNew(XpEvent event) => _db.transaction(() async {
    final existing =
        await (_db.select(_db.xpEvents)..where(
              (e) =>
                  e.source.equalsValue(event.source) &
                  e.sourceId.equals(event.sourceId),
            ))
            .getSingleOrNull();
    if (existing != null) return false;
    await _db
        .into(_db.xpEvents)
        .insert(
          XpEventsCompanion.insert(
            source: event.source,
            sourceId: event.sourceId,
            amount: event.amount,
            attribute: event.attribute,
            createdAt: event.createdAt,
          ),
        );
    return true;
  });

  @override
  Future<int> countBetween(XpSource source, DateTime from, DateTime to) async {
    final count = _db.xpEvents.id.count();
    final query = _db.selectOnly(_db.xpEvents)
      ..addColumns([count])
      ..where(
        _db.xpEvents.source.equalsValue(source) &
            _db.xpEvents.createdAt.isBiggerOrEqualValue(from) &
            _db.xpEvents.createdAt.isSmallerThanValue(to),
      );
    return (await query.getSingle()).read(count) ?? 0;
  }

  @override
  Future<List<XpEvent>> all() async =>
      (await _db.select(_db.xpEvents).get()).map(_toEvent).toList();

  @override
  Stream<List<XpEvent>> watchAll() => _db
      .select(_db.xpEvents)
      .watch()
      .map((rows) => rows.map(_toEvent).toList());

  static XpEvent _toEvent(XpEventRow r) => XpEvent(
    source: r.source,
    sourceId: r.sourceId,
    amount: r.amount,
    attribute: r.attribute,
    createdAt: r.createdAt,
  );
}

final xpRepositoryProvider = Provider<XpRepository>(
  (ref) => DriftXpRepository(ref.watch(appDatabaseProvider)),
);
