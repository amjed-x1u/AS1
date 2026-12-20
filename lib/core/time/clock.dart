import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the app gets "now" from.
///
/// Features read the time through this provider instead of calling
/// `DateTime.now()` directly, so tests can move time forward instantly
/// (for example to finish a 25-minute focus session in a second).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Ticks once a minute while something listens.
final _minuteTickProvider = StreamProvider<int>(
  (ref) => Stream.periodic(const Duration(minutes: 1), (i) => i),
);

/// The current time, refreshed every minute, for screens that must change
/// when time passes (for example a review that becomes due at midnight
/// while the app stays open).
final nowProvider = Provider<DateTime>((ref) {
  ref.watch(_minuteTickProvider);
  return ref.watch(clockProvider)();
});
