import 'package:elara/core/utils/date_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ElaraDateUtils & timezone-safe daily streaks (Scenario 10)', () {
    test('returns 0 streaks when no days completed', () {
      final result = ElaraDateUtils.computeStreaks(
        completedDateKeys: const [],
        todayKey: '2026-12-16',
      );
      expect(result.current, 0);
      expect(result.longest, 0);
    });

    test('preserves active streak through yesterday even before today is done', () {
      final result = ElaraDateUtils.computeStreaks(
        completedDateKeys: const [
          '2026-12-13',
          '2026-12-14',
          '2026-12-15',
        ],
        todayKey: '2026-12-16',
      );
      expect(result.current, 3);
      expect(result.longest, 3);
    });

    test('handles westward timezone travel where latest day appears +1 ahead', () {
      // User finished Dec 16 in Tokyo, then flew to San Francisco where it is still Dec 15.
      final result = ElaraDateUtils.computeStreaks(
        completedDateKeys: const [
          '2026-12-14',
          '2026-12-15',
          '2026-12-16',
        ],
        todayKey: '2026-12-15',
      );
      expect(result.current, 3);
      expect(result.longest, 3);
    });

    test('ignores rogue far-future date keys without wiping active streak', () {
      final result = ElaraDateUtils.computeStreaks(
        completedDateKeys: const [
          '2026-12-14',
          '2026-12-15',
          '2026-12-16',
          '2026-12-25', // Rogue future entry from temporary clock jump
        ],
        todayKey: '2026-12-16',
      );
      expect(result.current, 3);
      expect(result.longest, 3);
    });

    test('strictly rejects non-existent roll-over or unpadded date keys', () {
      expect(
        () => ElaraDateUtils.parseLocalDateKey('2026-02-31'),
        throwsFormatException,
      );
      expect(
        () => ElaraDateUtils.parseLocalDateKey('2026-2-5'),
        throwsFormatException,
      );
      expect(
        () => ElaraDateUtils.parseLocalDateKey('2026-13-01'),
        throwsFormatException,
      );
    });

    test('computes exact calendar day diffs across DST transitions and leap years', () {
      expect(
        ElaraDateUtils.calendarDaysBetween('2026-03-07', '2026-03-09'),
        2,
      );
      expect(
        ElaraDateUtils.calendarDaysBetween('2024-02-28', '2024-03-01'),
        2,
      );
    });

    test('resets current streak after missing more than 1 full day while keeping longest', () {
      final result = ElaraDateUtils.computeStreaks(
        completedDateKeys: const [
          '2026-12-01',
          '2026-12-02',
          '2026-12-03',
          '2026-12-04',
          '2026-12-10',
          '2026-12-11',
        ],
        todayKey: '2026-12-16',
      );
      expect(result.current, 0);
      expect(result.longest, 4);
    });
  });
}
