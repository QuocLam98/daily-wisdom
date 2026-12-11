import 'dart:io';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../core/config.dart';
import '../core/vn_time.dart';
import '../domain/daily_scheduler.dart';

/// Thông báo cục bộ hằng ngày (FR-014):
/// opt-in, một lần/ngày, im lặng mặc định, không gửi bù, tap mở đúng Quote ID.
///
/// Lên lịch trước [AppConfig.notificationHorizonDays] ngày với nội dung từng ngày;
/// được gia hạn mỗi lần mở app và bởi tác vụ nền định kỳ (Android).
class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _baseId = 1000;
  static const _channelId = 'daily_quote';
  static bool _ready = false;

  /// [onTap] nhận payload = quote id.
  static Future<void> init({void Function(String quoteId)? onTap}) async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Không tự hỏi quyền khi khởi tạo; chỉ hỏi khi người dùng bật (DEC-NTF-003).
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (r) {
        if (r.payload != null && onTap != null) onTap(r.payload!);
      },
    );
    _ready = true;
  }

  /// Quote id nếu app được mở từ thông báo.
  static Future<String?> launchPayload() async {
    final d = await _plugin.getNotificationAppLaunchDetails();
    return (d?.didNotificationLaunchApp ?? false) ? d!.notificationResponse?.payload : null;
  }

  /// Hỏi quyền OS một lần. Nếu bị từ chối, app chỉ hướng dẫn vào Settings, không hỏi lại (DEC-NTF-013).
  static Future<bool> requestPermission() async {
    if (Platform.isAndroid) {
      return await _plugin
              .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
              ?.requestNotificationsPermission() ??
          false;
    }
    return await _plugin
            .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, badge: false, sound: false) ??
        false;
  }

  static Future<void> cancelAll() => _plugin.cancelAll();

  static Future<void> reschedule({
    required DailyScheduler scheduler,
    required int notificationMinutes,
    required int rolloverMinutes,
    DateTime? now,
  }) async {
    await cancelAll();
    final nowUtc = (now ?? DateTime.now()).toUtc();
    final location = tz.getLocation('Asia/Ho_Chi_Minh');
    // Ngày lịch UTC+7 (không trừ giờ chuyển) của thời điểm hiện tại.
    final vnToday = VnTime.effectiveDay(nowUtc, 0);

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        'Lời dạy mỗi ngày',
        channelDescription: 'Một lời dạy mỗi ngày theo giờ bạn chọn',
        importance: Importance.low, // im lặng mặc định (DEC-NTF-009)
        priority: Priority.low,
        playSound: false,
        enableVibration: false,
        styleInformation: BigTextStyleInformation(''),
      ),
      iOS: DarwinNotificationDetails(presentSound: false, presentBadge: false),
    );

    var scheduled = 0;
    for (var i = 0; scheduled < AppConfig.notificationHorizonDays && i <= AppConfig.notificationHorizonDays; i++) {
      final day = vnToday.addDays(i);
      final fireUtc = day.startInstantUtc(notificationMinutes);
      if (!fireUtc.isAfter(nowUtc)) continue; // không gửi bù (DEC-NTF-015)
      // Nội dung = lời dạy của "ngày hiệu lực" tại thời điểm gửi -> khớp với widget.
      final quote = scheduler.quoteFor(VnTime.effectiveDay(fireUtc, rolloverMinutes));
      await _plugin.zonedSchedule(
        _baseId + i,
        AppConfig.appName,
        quote.widgetExcerpt,
        tz.TZDateTime.from(fireUtc, location),
        details,
        payload: quote.id,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle, // không cần quyền exact alarm
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
      scheduled++;
    }
  }
}
