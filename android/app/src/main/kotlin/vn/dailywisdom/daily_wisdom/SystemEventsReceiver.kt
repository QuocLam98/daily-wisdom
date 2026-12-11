package vn.dailywisdom.daily_wisdom

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Khởi động lại / đổi giờ / cập nhật app: vẽ lại widget và đặt lại alarm chuyển ngày. */
class SystemEventsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        DailyWisdomWidgetProvider.refreshAll(context)
    }
}
