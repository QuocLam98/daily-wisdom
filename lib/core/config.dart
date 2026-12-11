/// Cấu hình tĩnh của ứng dụng. Các giá trị TBD phải được PO duyệt trước Pilot.
class AppConfig {
  AppConfig._();

  static const appName = 'Lời Bác Mỗi Ngày';

  /// Lịch chung theo UTC+7 (DEC-HSW-005). Việt Nam không có DST nên dùng offset cố định.
  static const vnUtcOffset = Duration(hours: 7);

  /// Mốc tính vòng lặp lịch chung. Đổi mốc sẽ đổi toàn bộ lịch – chỉ đổi qua CR.
  static final scheduleAnchor = DateTime.utc(2026, 1, 1);

  /// Số ngày lịch widget được tính trước và ghi cho widget native.
  /// 366 ngày để widget vẫn đổi câu khi app không được mở trong thời gian dài (Offline First).
  static const widgetHorizonDays = 366;

  /// iOS giới hạn 64 pending notification; giữ dưới ngưỡng.
  static const notificationHorizonDays = 30;

  /// Mặc định giờ chuyển lời dạy 00:00 (DEC-HSW-021) và giờ thông báo 06:00 (DEC-NTF-004).
  static const defaultRolloverMinutes = 0;
  static const defaultNotificationMinutes = 6 * 60;

  /// Kiểm tra cập nhật khi mở app tối đa 1 lần/24h (DEC-DS-006).
  static const updateCooldown = Duration(hours: 24);

  /// Endpoint kho nội dung đã duyệt (HTTPS bắt buộc). TBD – để trống thì tắt cập nhật online.
  static const contentEndpoint = '';

  /// Khóa công khai Ed25519 tin cậy theo keyId (base64, 32 byte). Hỗ trợ thay khóa (DEC-PS-011).
  /// TBD – sinh bằng tools/content/keygen.mjs; KHÔNG commit khóa bí mật.
  static const trustedPublicKeys = <String, String>{};

  /// iOS App Group dùng chung giữa app và Widget Extension.
  static const iosAppGroupId = 'group.vn.dailywisdom';

  /// Tên widget native.
  static const androidWidgetProvider = 'DailyWisdomWidgetProvider';
  static const androidWidgetQualified =
      'vn.dailywisdom.daily_wisdom.DailyWisdomWidgetProvider';
  static const iosWidgetKind = 'DailyWisdomWidget';

  /// Deep link: dailywisdom://quote/<id>
  static const deepLinkScheme = 'dailywisdom';

  static const supportEmail = 'TBD'; // OI-112–114
  static const privacyPolicyUrl = 'TBD';
}
