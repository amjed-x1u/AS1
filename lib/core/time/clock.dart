import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where the app gets "now" from.
///
/// Features read the time through this provider instead of calling
/// `DateTime.now()` directly, so tests can move time forward instantly
/// (for example to finish a 25-minute focus session in a second).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);
