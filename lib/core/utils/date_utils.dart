import 'package:intl/intl.dart';

/// Timezone-safe local calendar date utilities.
///
/// ELARA stores daily activity and streak days as local `YYYY-MM-DD` strings
/// rather than UTC timestamps so crossing time zones or staying offline does
/// not spuriously break a user's streak.
abstract final class ElaraDateUtils {
  /// Returns the local `YYYY-MM-DD` calendar key for [dateTime].
  static String toLocalDateKey(DateTime dateTime) {
    final local = dateTime.isUtc ? dateTime.toLocal() : dateTime;
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Returns local midnight (`00:00:00`) for [daysAhead] calendar days after
  /// [reference]. Using calendar-day addition avoids DST 23h/25h drift and
  /// guarantees words reviewed late at night become due at the start of the
  /// target calendar day rather than late the next evening.
  static DateTime startOfLocalDay(DateTime reference, {int daysAhead = 0}) {
    final local = reference.isUtc ? reference.toLocal() : reference;
    return DateTime(local.year, local.month, local.day + daysAhead);
  }

  /// Strictly parses a `YYYY-MM-DD` date key, rejecting malformed strings and
  /// calendar roll-overs (e.g. `2026-02-31` or `2026-2-5`).
  static DateTime parseLocalDateKey(String key) {
    if (key.length != 10 || key[4] != '-' || key[7] != '-') {
      throw FormatException('Invalid local date key: $key');
    }
    final year = int.tryParse(key.substring(0, 4));
    final month = int.tryParse(key.substring(5, 7));
    final day = int.tryParse(key.substring(8, 10));
    if (year == null || month == null || day == null) {
      throw FormatException('Invalid local date key: $key');
    }
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      throw FormatException('Out-of-range calendar date key: $key');
    }
    final dt = DateTime(year, month, day);
    // Guard against Dart DateTime silent roll-over (e.g., Feb 31 -> Mar 3).
    if (dt.year != year || dt.month != month || dt.day != day) {
      throw FormatException('Non-existent calendar date key: $key');
    }
    return dt;
  }

  /// Converts a validated `YYYY-MM-DD` key to an exact UTC epoch-day integer
  /// for fast, DST-immune calendar arithmetic.
  static int toEpochDay(String key) {
    final dt = parseLocalDateKey(key);
    final utc = DateTime.utc(dt.year, dt.month, dt.day);
    return utc.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
  }

  static int calendarDaysBetween(String earlierKey, String laterKey) {
    return toEpochDay(laterKey) - toEpochDay(earlierKey);
  }

  static String addCalendarDays(String dateKey, int days) {
    final dt = parseLocalDateKey(dateKey);
    final utc = DateTime.utc(dt.year, dt.month, dt.day + days);
    final y = utc.year.toString().padLeft(4, '0');
    final m = utc.month.toString().padLeft(2, '0');
    final d = utc.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static String greetingFor(DateTime now) {
    final local = now.isUtc ? now.toLocal() : now;
    final hour = local.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  static String formattedToday(DateTime now) {
    final local = now.isUtc ? now.toLocal() : now;
    return DateFormat('EEEE, MMMM d').format(local);
  }

  static String shortWeekday(String dateKey) {
    final dt = parseLocalDateKey(dateKey);
    return DateFormat('EEEEE').format(dt);
  }

  /// Computes current and longest streaks from a sorted or unsorted set of
  /// completed local date keys (`YYYY-MM-DD`) in O(N log N) time using epoch-day
  /// integers.
  ///
  /// Time-zone & clock-jump resilience:
  /// - If the user crossed a time zone westward and has a recorded completion
  ///   dated `today + 1`, that day anchors the active streak cleanly.
  /// - If today is not yet completed, a streak active through yesterday stays
  ///   alive until the end of today.
  /// - Rogue future dates beyond `today + 1` (e.g., from a temporary clock
  ///   misconfiguration) are ignored for the active anchor instead of wiping
  ///   out a legitimate ongoing streak.
  static ({int current, int longest}) computeStreaks({
    required Iterable<String> completedDateKeys,
    required String todayKey,
  }) {
    final todayDay = toEpochDay(todayKey);
    final epochDaySet = <int>{};
    for (final key in completedDateKeys) {
      try {
        epochDaySet.add(toEpochDay(key));
      } on FormatException {
        // Ignore corrupted date entries safely.
      }
    }

    if (epochDaySet.isEmpty) {
      return (current: 0, longest: 0);
    }

    final sortedDays = epochDaySet.toList()..sort();

    var longest = 1;
    var run = 1;
    for (var i = 1; i < sortedDays.length; i++) {
      if (sortedDays[i] == sortedDays[i - 1] + 1) {
        run++;
        if (run > longest) longest = run;
      } else {
        run = 1;
      }
    }

    // Anchor on the freshest active day among {today + 1, today, yesterday}.
    int? anchor;
    if (epochDaySet.contains(todayDay + 1)) {
      anchor = todayDay + 1;
    } else if (epochDaySet.contains(todayDay)) {
      anchor = todayDay;
    } else if (epochDaySet.contains(todayDay - 1)) {
      anchor = todayDay - 1;
    }

    if (anchor == null) {
      return (current: 0, longest: longest);
    }

    var current = 0;
    var cursor = anchor;
    while (epochDaySet.contains(cursor)) {
      current++;
      cursor--;
    }

    return (current: current, longest: longest < current ? current : longest);
  }
}
