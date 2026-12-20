import 'package:flutter_test/flutter_test.dart';
import 'package:myday/core/utils/dates.dart';
import 'package:myday/core/utils/ids.dart';

void main() {
  group('day keys', () {
    test('round-trip a date as YYYY-MM-DD', () {
      final day = DateTime(2026, 3, 7, 22, 15);
      expect(toDayKey(day), '2026-03-07');
      expect(fromDayKey('2026-03-07'), DateTime(2026, 3, 7));
    });

    test('month key pads the month', () {
      expect(toMonthKey(2026, 4), '2026-04');
    });
  });

  group('writingStreak', () {
    final today = DateTime(2026, 12, 20, 18);

    test('is 0 with no entries', () {
      expect(writingStreak([], today), 0);
    });

    test('counts consecutive days ending today', () {
      final days = [DateTime(2026, 12, 20), DateTime(2026, 12, 19), DateTime(2026, 12, 18)];
      expect(writingStreak(days, today), 3);
    });

    test('still counts up to yesterday before writing today', () {
      final days = [DateTime(2026, 12, 19), DateTime(2026, 12, 18)];
      expect(writingStreak(days, today), 2);
    });

    test('stops at a gap', () {
      final days = [DateTime(2026, 12, 20), DateTime(2026, 12, 18)];
      expect(writingStreak(days, today), 1);
    });

    test('crosses month and year boundaries', () {
      final days = [DateTime(2027, 1, 1), DateTime(2026, 12, 31), DateTime(2026, 12, 30)];
      expect(writingStreak(days, DateTime(2027, 1, 1)), 3);
    });

    test('is 0 when the last entry was two days ago', () {
      expect(writingStreak([DateTime(2026, 12, 18)], today), 0);
    });
  });

  test('newId makes distinct version-4 UUIDs', () {
    final ids = {for (var i = 0; i < 1000; i++) newId()};
    expect(ids, hasLength(1000));
    expect(
      ids.first,
      matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')),
    );
  });

  test('dayOfYear counts from 1 January, leap years included', () {
    expect(dayOfYear(DateTime(2026)), 1);
    expect(dayOfYear(DateTime(2026, 12, 20, 23, 59)), 354);
    expect(dayOfYear(DateTime(2028, 12, 31)), 366);
  });

  test('weekOf starts on the chosen day and crosses months', () {
    // 1 December 2026 is a Tuesday.
    final sunday = weekOf(DateTime(2026, 12), 0);
    expect(sunday.first, DateTime(2026, 11, 29));
    expect(sunday.last, DateTime(2026, 12, 5));
    expect(weekOf(DateTime(2026, 12, 20), 1).first, DateTime(2026, 12, 14));
    expect(weekOf(DateTime(2026, 12, 20), 0).first, DateTime(2026, 12, 20));
  });
}
