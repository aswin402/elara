import 'package:intl/intl.dart';

/// Timezone-safe local calendar date utilities.
///
/// ELARA stores daily activity and streak days as local `YYYY-MM-DD` strings
/// rather than UTC timestamps so crossing time zones or staying offline does
/// not spuriously break a user's streak.
abstract final class ElaraDateUtils {
  static String toLocalDateKey(DateTime dateTime) {
    final local = dateTime.isUtc ? dateTime.toLocal() : dateTime;
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseLocalDateKey(String key) {
    final parts = key.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid local date key: $key');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static int calendarDaysBetween(String earlierKey, String laterKey) {
    final a = parseLocalDateKey(earlierKey);
    final b = parseLocalDateKey(laterKey);
    // Use UTC midnight of the calendar components so DST 23h/25h days never skew diffs.
    final utcA = DateTime.utc(a.year, a.month, a.day);
    final utcB = DateTime.utc(b.year, b.month, b.day);
    return utcB.difference(utcA).inDays;
  }

  static String addCalendarDays(String dateKey, int days) {
    final dt = parseLocalDateKey(dateKey);
    final utc = DateTime.utc(dt.year, dt.month, dt.day).add(Duration(days: days));
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String greetingFor(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String formattedToday(DateTime now) {
    return DateFormat('EEEE, MMMM d').format(now);
  }

  static String shortWeekday(String dateKey) {
    final dt = parseLocalDateKey(dateKey);
    return DateFormat('E').format(dt).substring(0, 1);
  }

  /// Computes current and longest streaks from a sorted or unsorted set of
  /// completed local date keys (`YYYY-MM-DD`).
  ///
  /// Time-zone resilience:
  /// - If the user crossed a time zone forward or backward and has a recorded
  ///   completion dated "tomorrow" relative to local clock (`diff == -1`), that
  ///   day is treated as part of the unbroken active streak rather than resetting it.
  /// - If today is not yet completed, a streak active through yesterday remains
  ///   alive until the end of today.
  static ({int current, int longest}) computeStreaks({
    required Iterable<String> completedDateKeys,
    required String todayKey,
  }) {
    final unique = completedDateKeys.toSet().toList()..sort();
    if (unique.isEmpty) {
      return (current: 0, longest: 0);
    }

    var longest = 1;
    var run = 1;
    for (var i = 1; i < unique.length; i++) {
      final diff = calendarDaysBetween(unique[i - 1], unique[i]);
      if (diff == 1) {
        run++;
        if (run > longest) longest = run;
      } else if (diff > 1) {
        run = 1;
      }
    }

    // Determine the latest date key anchored near today.
    final latest = unique.last;
    final daysSinceLatest = calendarDaysBetween(latest, todayKey);
    // Active if latest is today (0), yesterday (1), or +1 day ahead due to westward TZ jump (-1).
    if (daysSinceLatest > 1 || daysSinceLatest < -1) {
      return (current: 0, longest: longest);
    }

    var current = 1;
    for (var i = unique.length - 2; i >= 0; i--) {
      final diff = calendarDaysBetween(unique[i], unique[i + 1]);
      if (diff == 1) {
        current++;
      } else {
        break;
      }
    }

    return (current: current, longest: longest < current ? current : longest);
  }
}
