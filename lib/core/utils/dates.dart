/// Date helpers. An entry's day is stored as `YYYY-MM-DD` text so it means the
/// same calendar day wherever the phone is, with no time zone attached.
library;

/// Drops the time part: midnight of the same local day.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String toDayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime fromDayKey(String key) {
  final parts = key.split('-');
  return DateTime(int.parse(parts[0]), int.parse(parts[1]), int.parse(parts[2]));
}

/// `YYYY-MM` prefix used to match every day of a month.
String toMonthKey(int year, int month) =>
    '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}';

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Number of days in a row, ending today, that have at least one entry.
///
/// If nothing is written yet today the streak still counts up to yesterday,
/// so it doesn't reset in the morning before the user writes.
int writingStreak(Iterable<DateTime> writtenDays, DateTime today) {
  final days = writtenDays.map(toDayKey).toSet();
  var cursor = dateOnly(today);
  if (!days.contains(toDayKey(cursor))) {
    cursor = cursor.subtract(const Duration(days: 1));
  }
  var streak = 0;
  while (days.contains(toDayKey(cursor))) {
    streak++;
    // Build the previous day from parts, not by subtracting 24 h, so
    // daylight-saving changes can't skip or repeat a day.
    cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
  }
  return streak;
}
