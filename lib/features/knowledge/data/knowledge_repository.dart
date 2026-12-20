import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/card_progress.dart';
import '../domain/knowledge_card.dart';

/// Loads the Knowledge Cards that ship with the app.
class KnowledgeContent {
  KnowledgeContent(this._bundle);

  final AssetBundle _bundle;
  static const path = 'assets/content/knowledge_cards.json';

  Future<List<KnowledgeCard>> loadCards() async {
    final json = jsonDecode(await _bundle.loadString(path));
    return [
      for (final c in json['cards'] as List)
        KnowledgeCard.fromJson(c as Map<String, dynamic>),
    ];
  }
}

final knowledgeContentProvider = Provider<KnowledgeContent>(
  (ref) => KnowledgeContent(rootBundle),
);

/// Reads and writes the user's progress on cards.
abstract interface class CardProgressRepository {
  Stream<Map<String, CardProgress>> watchAll();

  /// Saves a newly completed card. Does nothing if it was already completed.
  Future<void> complete(CardProgress progress);

  Future<void> updateSchedule(String cardId, int step, DateTime? next);
}

class DriftCardProgressRepository implements CardProgressRepository {
  DriftCardProgressRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<Map<String, CardProgress>> watchAll() => _db
      .select(_db.cardProgressTable)
      .watch()
      .map((rows) => {for (final r in rows) r.cardId: _toProgress(r)});

  @override
  Future<void> complete(CardProgress p) => _db
      .into(_db.cardProgressTable)
      .insert(
        CardProgressTableCompanion.insert(
          cardId: p.cardId,
          completedAt: p.completedAt,
          reflection: Value(p.reflection),
          reviewStep: Value(p.reviewStep),
          nextReviewAt: Value(p.nextReviewAt),
        ),
        mode: InsertMode.insertOrIgnore,
      );

  @override
  Future<void> updateSchedule(String cardId, int step, DateTime? next) =>
      (_db.update(
        _db.cardProgressTable,
      )..where((c) => c.cardId.equals(cardId))).write(
        CardProgressTableCompanion(
          reviewStep: Value(step),
          nextReviewAt: Value(next),
        ),
      );

  static CardProgress _toProgress(CardProgressRow r) => CardProgress(
    cardId: r.cardId,
    completedAt: r.completedAt,
    reflection: r.reflection,
    reviewStep: r.reviewStep,
    nextReviewAt: r.nextReviewAt,
  );
}

final cardProgressRepositoryProvider = Provider<CardProgressRepository>(
  (ref) => DriftCardProgressRepository(ref.watch(appDatabaseProvider)),
);
