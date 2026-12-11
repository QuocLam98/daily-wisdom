import 'package:daily_wisdom/core/vn_time.dart';
import 'package:daily_wisdom/data/models.dart';
import 'package:daily_wisdom/domain/daily_scheduler.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _q(String id, int order) => {
      'id': id,
      'order': order,
      'text': 'text $id',
      'author': 'a',
      'topic': 't',
      'source': 's',
      'reviewStatus': 'approved',
    };

ContentPack _pack({List<String> revoked = const [], List<Map<String, dynamic>> special = const []}) =>
    ContentPack.fromJson({
      'schemaVersion': 1,
      'contentVersion': 'test',
      'sequence': 1,
      'topics': [
        {'id': 't', 'name': 'T'}
      ],
      'quotes': [_q('A', 1), _q('B', 2), _q('C', 3)],
      'specialDays': special,
      'revoked': revoked,
    }, sizeBytes: 0);

void main() {
  group('VnTime.effectiveDay', () {
    test('00:00 UTC+7 rollover', () {
      // 2026-12-10 17:00 UTC = 2026-12-11 00:00 UTC+7
      expect(VnTime.effectiveDay(DateTime.utc(2026, 12, 10, 16, 59), 0).iso, '2026-12-10');
      expect(VnTime.effectiveDay(DateTime.utc(2026, 12, 10, 17, 0), 0).iso, '2026-12-11');
    });

    test('custom rollover 05:00 keeps previous day before 05:00', () {
      // 2026-12-11 03:00 UTC+7
      expect(VnTime.effectiveDay(DateTime.utc(2026, 12, 10, 20), 300).iso, '2026-12-10');
      // 2026-12-11 05:00 UTC+7
      expect(VnTime.effectiveDay(DateTime.utc(2026, 12, 10, 22), 300).iso, '2026-12-11');
    });

    test('startInstantUtc', () {
      expect(const CalendarDay(2026, 12, 11).startInstantUtc(6 * 60), DateTime.utc(2026, 12, 10, 23));
    });
  });

  group('DailyScheduler', () {
    test('cycles through active quotes by order from anchor', () {
      final s = DailyScheduler(_pack());
      final d0 = const CalendarDay(2026, 1, 1);
      expect([for (var i = 0; i < 4; i++) s.quoteFor(d0.addDays(i)).id], ['A', 'B', 'C', 'A']);
    });

    test('same day -> same quote (deterministic, common schedule)', () {
      final day = const CalendarDay(2027, 3, 15);
      expect(DailyScheduler(_pack()).quoteFor(day).id, DailyScheduler(_pack()).quoteFor(day).id);
    });

    test('dates before anchor still valid', () {
      expect(DailyScheduler(_pack()).quoteFor(const CalendarDay(2025, 12, 31)).id, 'C');
    });

    test('special day overrides cycle', () {
      final s = DailyScheduler(_pack(special: [
        {'monthDay': '05-19', 'quoteId': 'C'}
      ]));
      expect(s.quoteFor(const CalendarDay(2027, 5, 19)).id, 'C');
      expect(s.quoteFor(const CalendarDay(2028, 5, 19)).id, 'C');
    });

    test('revoked quotes are skipped, including special days', () {
      final s = DailyScheduler(_pack(revoked: ['B'], special: [
        {'monthDay': '05-19', 'quoteId': 'B'}
      ]));
      final ids = s.horizon(const CalendarDay(2026, 1, 1), 10).map((e) => e.quote.id).toSet();
      expect(ids, {'A', 'C'});
    });

    test('pin keeps today stable across content update if still valid', () {
      final today = const CalendarDay(2026, 1, 2); // cycle -> B
      final s = DailyScheduler(_pack(), pin: (day: today, quoteId: 'C'));
      expect(s.quoteFor(today).id, 'C');
      expect(s.quoteFor(today.addDays(1)).id, 'C'); // ngày sau theo lịch
    });

    test('pin ignored if pinned quote was revoked', () {
      final today = const CalendarDay(2026, 1, 2);
      final s = DailyScheduler(_pack(revoked: ['C']), pin: (day: today, quoteId: 'C'));
      expect(s.quoteFor(today).id, isNot('C'));
    });
  });

  test('ContentPack rejects newer schema', () {
    expect(
      () => ContentPack.fromJson({'schemaVersion': 99}, sizeBytes: 0),
      throwsFormatException,
    );
  });
}
