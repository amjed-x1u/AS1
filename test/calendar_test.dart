import 'package:flutter_test/flutter_test.dart';
import 'package:student_system/features/progress/domain/history.dart';
import 'package:student_system/features/progression/domain/progression.dart';
import 'package:student_system/features/progression/domain/xp_rules.dart';

XpEvent ev(DateTime t, int amount) => XpEvent(
  source: XpSource.focusSession,
  sourceId: '$t',
  amount: amount,
  attribute: Attribute.focus,
  createdAt: t,
);

void main() {
  // 19 December 2026 is a Saturday.
  final now = DateTime(2026, 12, 19, 15);

  test('rows start on the given first day and end with today', () {
    // Sunday first: today is the last square, nothing is empty.
    var grid = History.calendar(const [], now, firstDayOfWeek: 0);
    expect(grid, hasLength(5));
    expect(grid.last.last!.day, DateTime(2026, 12, 19));
    expect(grid.first.first!.day, DateTime(2026, 11, 15));
    expect(grid.first.first!.day.weekday, DateTime.sunday);

    // Saturday first (common in Arabic-speaking countries): today starts
    // the last row and the 6 days after it are empty.
    grid = History.calendar(const [], now, firstDayOfWeek: 6);
    expect(grid.last.first!.day, DateTime(2026, 12, 19));
    expect(grid.last.skip(1), everyElement(isNull));
    expect(grid.first.first!.day.weekday, DateTime.saturday);

    // Monday first: the last Sunday square is still in the future.
    grid = History.calendar(const [], now, firstDayOfWeek: 1);
    expect(grid.last[5]!.day, DateTime(2026, 12, 19));
    expect(grid.last[6], isNull);
  });

  test('XP lands on the right day and sets the shade', () {
    final grid = History.calendar(
      [
        ev(DateTime(2026, 12, 19, 9), 30),
        ev(DateTime(2026, 12, 19, 20), 40),
        ev(DateTime(2026, 12, 17, 9), 10),
        ev(DateTime(2026, 10, 1), 99), // too old for the grid
      ],
      now,
    );
    final days = {
      for (final d in grid.expand((r) => r).whereType<DayXp>()) d.day: d.xp,
    };
    expect(days[DateTime(2026, 12, 19)], 70);
    expect(days[DateTime(2026, 12, 17)], 10);
    expect(days.values.where((xp) => xp > 0), hasLength(2));
    expect(History.level(0), 0);
    expect(History.level(10), 1);
    expect(History.level(30), 2);
    expect(History.level(70), 3);
  });
}
