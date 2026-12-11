import 'dart:convert';
import 'dart:io';

import 'package:home_widget/home_widget.dart';

import '../core/config.dart';
import '../core/vn_time.dart';
import '../domain/daily_scheduler.dart';

/// Ghi lịch đã tính sẵn cho widget native (Android AppWidget / iOS WidgetKit).
///
/// Widget native KHÔNG cần app chạy: nó tự chọn mục theo "ngày hiệu lực" UTC+7
/// từ danh sách này, nên vẫn đổi lời dạy mỗi ngày khi offline / app không mở.
class WidgetBridge {
  static const scheduleKey = 'dw_schedule';

  static Future<void> init() async {
    if (Platform.isIOS) await HomeWidget.setAppGroupId(AppConfig.iosAppGroupId);
  }

  static Future<void> publish({
    required DailyScheduler scheduler,
    required int rolloverMinutes,
    DateTime? now,
  }) async {
    final today = VnTime.effectiveDay(now ?? DateTime.now(), rolloverMinutes);
    final days = scheduler.horizon(today, AppConfig.widgetHorizonDays);
    final data = {
      'v': 1,
      'rollover': rolloverMinutes,
      'utcOffsetMinutes': AppConfig.vnUtcOffset.inMinutes,
      'contentVersion': scheduler.pack.contentVersion,
      'days': [
        for (final e in days)
          {
            'd': e.day.iso,
            'id': e.quote.id,
            't': e.quote.widgetExcerpt,
            'l': e.quote.lockExcerpt ?? e.quote.widgetExcerpt,
            if (e.quote.inlineExcerpt != null) 'i': e.quote.inlineExcerpt,
            's': e.quote.author,
          },
      ],
    };
    await HomeWidget.saveWidgetData<String>(scheduleKey, jsonEncode(data));
    await HomeWidget.updateWidget(
      qualifiedAndroidName: AppConfig.androidWidgetQualified,
      iOSName: AppConfig.iosWidgetKind,
    );
  }

  /// Quick add nếu launcher hỗ trợ (DEC-UJ-004). Chỉ Android.
  static Future<bool> isPinSupported() async =>
      Platform.isAndroid && (await HomeWidget.isRequestPinWidgetSupported() ?? false);

  static Future<void> requestPin() =>
      HomeWidget.requestPinWidget(qualifiedAndroidName: AppConfig.androidWidgetQualified);
}
