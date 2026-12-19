/// Knowledge Cards: short, evidence-labelled ideas, each linked to an action.
///
/// Cards are content, written by hand in `assets/content/knowledge_cards.json`
/// in English and Arabic. Only the user's progress on them is stored in the
/// database.
library;

import '../../progression/domain/xp_rules.dart';

/// A piece of text in every supported language.
class LocalizedText {
  const LocalizedText(this.values);

  factory LocalizedText.fromJson(Map<String, dynamic> json) =>
      LocalizedText(json.map((k, v) => MapEntry(k, v as String)));

  final Map<String, String> values;

  /// The text in [languageCode], or English when that is missing.
  String of(String languageCode) => values[languageCode] ?? values['en']!;
}

/// How strong the science behind a card is. Shown on every card.
enum EvidenceLevel { established, emerging, hypothesis }

enum ActionKind { workout, study, experiment, reflection }

class CardQuestion {
  const CardQuestion({
    required this.prompt,
    required this.options,
    required this.answer,
    required this.explanation,
  });

  factory CardQuestion.fromJson(Map<String, dynamic> json) => CardQuestion(
    prompt: LocalizedText.fromJson(json['prompt']),
    options: [
      for (final o in json['options'] as List) LocalizedText.fromJson(o),
    ],
    answer: json['answer'] as int,
    explanation: LocalizedText.fromJson(json['explanation']),
  );

  final LocalizedText prompt;
  final List<LocalizedText> options;

  /// Index of the correct option.
  final int answer;
  final LocalizedText explanation;
}

class CardAction {
  const CardAction({
    required this.kind,
    required this.minutes,
    required this.instructions,
    this.gentle,
    this.safety,
  });

  factory CardAction.fromJson(Map<String, dynamic> json) => CardAction(
    kind: ActionKind.values.byName(json['kind']),
    minutes: json['minutes'] as int,
    instructions: LocalizedText.fromJson(json['instructions']),
    gentle: json['gentle'] == null
        ? null
        : LocalizedText.fromJson(json['gentle']),
    safety: json['safety'] == null
        ? null
        : LocalizedText.fromJson(json['safety']),
  );

  final ActionKind kind;
  final int minutes;
  final LocalizedText instructions;

  /// A gentler version for users whose safety check suggested caution.
  final LocalizedText? gentle;
  final LocalizedText? safety;
}

class Source {
  const Source({required this.title, required this.url});

  final String title;
  final String url;
}

class KnowledgeCard {
  const KnowledgeCard({
    required this.id,
    required this.topic,
    required this.attribute,
    required this.evidence,
    required this.minutes,
    required this.icon,
    required this.title,
    required this.summary,
    required this.body,
    required this.questions,
    required this.action,
    required this.reflection,
    required this.sources,
  });

  factory KnowledgeCard.fromJson(Map<String, dynamic> json) => KnowledgeCard(
    id: json['id'],
    topic: json['topic'],
    attribute: Attribute.values.byName(json['attribute']),
    evidence: EvidenceLevel.values.byName(json['evidence']),
    minutes: json['minutes'],
    icon: json['icon'],
    title: LocalizedText.fromJson(json['title']),
    summary: LocalizedText.fromJson(json['summary']),
    body: LocalizedText.fromJson(json['body']),
    questions: [
      for (final q in json['questions'] as List) CardQuestion.fromJson(q),
    ],
    action: CardAction.fromJson(json['action']),
    reflection: LocalizedText.fromJson(json['reflection']),
    sources: [
      for (final s in json['sources'] as List)
        Source(title: s['title'], url: s['url']),
    ],
  );

  final String id;
  final String topic;

  /// The attribute the card's action develops.
  final Attribute attribute;
  final EvidenceLevel evidence;

  /// Reading time.
  final int minutes;

  /// Name of a Material icon, mapped in the presentation layer.
  final String icon;
  final LocalizedText title;
  final LocalizedText summary;
  final LocalizedText body;
  final List<CardQuestion> questions;
  final CardAction action;
  final LocalizedText reflection;
  final List<Source> sources;

  /// Whether every word of [query] appears in the card's title, summary or
  /// text, in any language. Case, Arabic short vowels and letter variants
  /// (such as أ and ا) are ignored. An empty query matches every card.
  bool matches(String query) {
    final words = normalizeForSearch(query)
        .split(' ')
        .where((w) => w.isNotEmpty);
    if (words.isEmpty) return true;
    final haystack = normalizeForSearch(
      [
        for (final t in [title, summary, body]) ...t.values.values,
      ].join(' '),
    );
    return words.every(haystack.contains);
  }
}

/// Lower-cases [text] and evens out Arabic spelling so that searches are
/// forgiving: removes short vowels and tatweel, and treats أ إ آ as ا,
/// ة as ه and ى as ي. Runs of spaces become one space.
String normalizeForSearch(String text) => text
    .toLowerCase()
    .replaceAll(RegExp('[\u064B-\u0652\u0640]'), '')
    .replaceAll(RegExp('[\u0623\u0625\u0622]'), '\u0627')
    .replaceAll('\u0629', '\u0647')
    .replaceAll('\u0649', '\u064A')
    .replaceAll(RegExp(r'\s+'), ' ')
    .trim();
