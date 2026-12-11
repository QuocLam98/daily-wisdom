import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:workmanager/workmanager.dart';

import '../core/vn_time.dart';
import '../data/content_repository.dart';
import '../data/models.dart';
import '../data/settings_store.dart';
import '../domain/daily_scheduler.dart';
import 'notification_service.dart';
import 'widget_bridge.dart';

/// Đồng bộ trạng thái chạy ngầm: lịch widget + lịch thông báo.
/// Gọi khi: mở app, đổi cài đặt, cập nhật nội dung, và tác vụ nền định kỳ.
class BackgroundSync {
  static const taskName = 'dw.refreshSchedules';
  static const uniqueName = 'dw-periodic-refresh';

  /// Xác định daily hôm nay và ghim lại để cập nhật kho giữa ngày không đổi daily (DEC-DS-021).
  static Future<DailyScheduler> buildScheduler(ContentPack pack, SettingsStore settings, {DateTime? now}) async {
    final today = VnTime.effectiveDay(now ?? DateTime.now(), settings.rolloverMinutes);
    final pin = settings.pin;
    final scheduler = DailyScheduler(pack, pin: pin);
    final todayQuote = scheduler.quoteFor(today);
    if (pin == null || pin.day != today || pin.quoteId != todayQuote.id) {
      await settings.setPin(today, todayQuote.id);
    }
    return DailyScheduler(pack, pin: (day: today, quoteId: todayQuote.id));
  }

  static Future<void> syncAll({
    required ContentPack pack,
    required SettingsStore settings,
  }) async {
    final scheduler = await buildScheduler(pack, settings);
    await WidgetBridge.publish(scheduler: scheduler, rolloverMinutes: settings.rolloverMinutes);
    if (settings.notificationsEnabled) {
      await NotificationService.reschedule(
        scheduler: scheduler,
        notificationMinutes: settings.notificationMinutes,
        rolloverMinutes: settings.rolloverMinutes,
      );
    } else {
      await NotificationService.cancelAll();
    }
  }

  /// Android: WorkManager định kỳ gia hạn lịch (không cần mạng, không cần mở app).
  /// iOS: WidgetKit tự đổi timeline từ dữ liệu 366 ngày; thông báo gia hạn khi mở app.
  static Future<void> registerPeriodic() async {
    if (!Platform.isAndroid) return;
    await Workmanager().initialize(callbackDispatcher);
    await Workmanager().registerPeriodicTask(
      uniqueName,
      taskName,
      frequency: const Duration(hours: 12), // không ràng buộc mạng: chỉ tính lịch cục bộ
    );
  }
}

/// Entry point chạy ở isolate nền (WorkManager).
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, _) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      final settings = await SettingsStore.open();
      await settings.reload();
      final repo = ContentRepository();
      final pack = await repo.load();
      await NotificationService.init();
      await BackgroundSync.syncAll(pack: pack, settings: settings);
      return true;
    } catch (_) {
      return false; // WorkManager sẽ thử lại theo backoff
    }
  });
}
