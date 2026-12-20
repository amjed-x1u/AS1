import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/time/clock.dart';
import '../../onboarding/application/profile_controller.dart';
import '../../settings/data/settings_repository.dart';
import '../domain/study.dart';
import 'study_providers.dart';

/// The focus session that is open right now, as it is saved on the device.
///
/// Only start times are saved, never a countdown, so nothing has to be
/// written every second and the time is right after a restart.
class ActiveFocus {
  const ActiveFocus({
    required this.subjectId,
    required this.plannedMinutes,
    required this.startedAt,
    required this.focusedBefore,
    required this.runningSince,
    required this.atCheckout,
    this.notes = '',
    this.rating,
  });

  final int subjectId;
  final int plannedMinutes;
  final DateTime startedAt;
  final Duration focusedBefore;

  /// `null` while paused or at the check-out.
  final DateTime? runningSince;
  final bool atCheckout;

  /// What the user has typed at the check-out so far, so closing the app
  /// does not lose it.
  final String notes;

  /// The self-rating chosen at the check-out so far, 1 to 5.
  final int? rating;

  String encode() => jsonEncode({
    'subjectId': subjectId,
    'plannedMinutes': plannedMinutes,
    'startedAt': startedAt.millisecondsSinceEpoch,
    'focusedBefore': focusedBefore.inMilliseconds,
    'runningSince': runningSince?.millisecondsSinceEpoch,
    'atCheckout': atCheckout,
    if (notes.isNotEmpty) 'notes': notes,
    if (rating != null) 'rating': rating,
  });

  /// Returns `null` when [text] is missing or damaged.
  static ActiveFocus? decode(String? text) {
    if (text == null) return null;
    try {
      final json = jsonDecode(text);
      if (json
          case {
            'subjectId': final int subjectId,
            'plannedMinutes': final int plannedMinutes,
            'startedAt': final int startedAt,
            'focusedBefore': final int focusedBefore,
            'runningSince': final int? runningSince,
            'atCheckout': final bool atCheckout,
          }
          when plannedMinutes > 0) {
        final notes = json['notes'];
        final rating = json['rating'];
        return ActiveFocus(
          subjectId: subjectId,
          plannedMinutes: plannedMinutes,
          startedAt: DateTime.fromMillisecondsSinceEpoch(startedAt),
          focusedBefore: Duration(milliseconds: focusedBefore),
          runningSince: runningSince == null
              ? null
              : DateTime.fromMillisecondsSinceEpoch(runningSince),
          atCheckout: atCheckout,
          notes: notes is String ? notes : '',
          rating: rating is int && rating >= 1 && rating <= 5 ? rating : null,
        );
      }
    } on FormatException {
      // Not JSON: treat it as no session.
    }
    return null;
  }
}

/// Remembers the open focus session, so closing or reloading the app does
/// not lose it.
class ActiveFocusController extends AsyncNotifier<ActiveFocus?> {
  static const _key = 'activeFocus';

  /// Older sessions are forgotten: nobody is still in them.
  static const maxAge = Duration(hours: 12);

  bool _changed = false;
  ActiveFocus? _latest;

  @override
  Future<ActiveFocus?> build() async {
    _changed = false;
    // Read again after a reset or a restored backup.
    ref.watch(profileControllerProvider);
    final now = ref.read(clockProvider)();
    final text = await ref.read(settingsRepositoryProvider).read(_key);
    // A session may have started while this was reading.
    if (_changed) return _latest;
    final saved = ActiveFocus.decode(text);
    if (saved == null) return null;
    final age = now.difference(saved.startedAt);
    return age.isNegative || age > maxAge ? null : saved;
  }

  void save(ActiveFocus focus) => _set(focus);

  /// Forgets the session of [subjectId]; another subject's is left alone.
  void clear(int subjectId) {
    final open = _changed ? _latest : state.value;
    if (open?.subjectId == subjectId) _set(null);
  }

  void _set(ActiveFocus? focus) {
    _changed = true;
    _latest = focus;
    state = AsyncData(focus);
    ref
        .read(settingsRepositoryProvider)
        .write(_key, focus?.encode())
        // The timer must keep working even if the copy cannot be saved.
        .catchError((Object e) => debugPrint('Focus session not saved: $e'));
  }
}

final activeFocusProvider =
    AsyncNotifierProvider<ActiveFocusController, ActiveFocus?>(
      ActiveFocusController.new,
    );

/// The subject of the open focus session, or `null` when there is none.
final activeFocusSubjectProvider = Provider<Subject?>((ref) {
  final id = ref.watch(activeFocusProvider).value?.subjectId;
  if (id == null) return null;
  final subjects = ref.watch(subjectsProvider).value ?? const <Subject>[];
  return subjects.where((s) => s.id == id).firstOrNull;
});
