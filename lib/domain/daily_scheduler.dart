import '../core/config.dart';
import '../core/vn_time.dart';
import '../data/models.dart';

/// Lịch chung theo ngày (DEC-CM-006): mọi người dùng cùng một lời dạy cùng ngày.
/// - Lặp vòng qua các câu đang hiệu lực theo `order`.
/// - Ngày kỷ niệm ưu tiên (DEC-HSW-007) nếu câu đó còn hiệu lực.
/// - Tính hoàn toàn cục bộ, không cần mạng.
class DailyScheduler {
  final ContentPack pack;

  /// Ghim lời dạy "hôm nay" để cập nhật kho giữa ngày không đổi daily nếu còn hợp lệ (DEC-DS-021).
  final ({CalendarDay day, String quoteId})? pin;

  DailyScheduler(this.pack, {this.pin});

  Quote quoteFor(CalendarDay day) {
    final p = pin;
    if (p != null && p.day == day) {
      final pinned = pack.byId(p.quoteId);
      if (pinned != null) return pinned;
    }
    for (final s in pack.specialDays) {
      if (s.monthDay == day.monthDay) {
        final q = pack.byId(s.quoteId);
        if (q != null) return q;
      }
    }
    final list = pack.active;
    final idx = day.daysSince(AppConfig.scheduleAnchor) % list.length;
    return list[idx < 0 ? idx + list.length : idx];
  }

  /// Lịch [days] ngày bắt đầu từ [from].
  List<({CalendarDay day, Quote quote})> horizon(CalendarDay from, int days) => [
        for (var i = 0; i < days; i++) (day: from.addDays(i), quote: quoteFor(from.addDays(i))),
      ];
}
