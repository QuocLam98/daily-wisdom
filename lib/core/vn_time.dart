import 'config.dart';

/// Ngày lịch (không giờ) theo UTC+7.
class CalendarDay implements Comparable<CalendarDay> {
  final int year;
  final int month;
  final int day;

  const CalendarDay(this.year, this.month, this.day);

  factory CalendarDay.fromUtc(DateTime utcDate) =>
      CalendarDay(utcDate.year, utcDate.month, utcDate.day);

  /// Parse "yyyy-MM-dd".
  factory CalendarDay.parse(String s) {
    final p = s.split('-').map(int.parse).toList();
    return CalendarDay(p[0], p[1], p[2]);
  }

  DateTime get _utc => DateTime.utc(year, month, day);

  CalendarDay addDays(int n) => CalendarDay.fromUtc(_utc.add(Duration(days: n)));

  int daysSince(DateTime anchorUtc) =>
      _utc.difference(DateTime.utc(anchorUtc.year, anchorUtc.month, anchorUtc.day)).inDays;

  /// "MM-dd" để so khớp ngày kỷ niệm lặp hằng năm.
  String get monthDay => '${_2(month)}-${_2(day)}';

  String get iso => '$year-${_2(month)}-${_2(day)}';

  String get displayVi => '${_2(day)}/${_2(month)}/$year';

  /// Thời điểm (UTC) bắt đầu ngày này theo giờ chuyển [rolloverMinutes] ở UTC+7.
  DateTime startInstantUtc(int rolloverMinutes) =>
      _utc.add(Duration(minutes: rolloverMinutes)).subtract(AppConfig.vnUtcOffset);

  @override
  int compareTo(CalendarDay o) => _utc.compareTo(o._utc);

  @override
  bool operator ==(Object o) => o is CalendarDay && o.iso == iso;

  @override
  int get hashCode => iso.hashCode;

  @override
  String toString() => iso;

  static String _2(int v) => v.toString().padLeft(2, '0');
}

class VnTime {
  VnTime._();

  /// "Ngày hiệu lực" của lịch: giờ UTC+7 trừ giờ chuyển lời dạy.
  /// VD: giờ chuyển 05:00 thì 03:00 ngày 11 vẫn thuộc ngày 10.
  static CalendarDay effectiveDay(DateTime instant, int rolloverMinutes) {
    final vn = instant.toUtc().add(AppConfig.vnUtcOffset).subtract(Duration(minutes: rolloverMinutes));
    return CalendarDay(vn.year, vn.month, vn.day);
  }

  static String formatMinutes(int minutes) =>
      '${(minutes ~/ 60).toString().padLeft(2, '0')}:${(minutes % 60).toString().padLeft(2, '0')}';
}
