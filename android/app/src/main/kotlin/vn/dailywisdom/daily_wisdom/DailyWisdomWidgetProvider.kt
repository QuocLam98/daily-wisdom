package vn.dailywisdom.daily_wisdom

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent

/**
 * Widget "Lời Bác Mỗi Ngày" (Home Medium ưu tiên, co giãn Small/Large).
 * Chạy ngầm: mỗi lần chuyển ngày, AlarmManager (inexact, không cần quyền exact alarm)
 * gửi ACTION_ROLLOVER để vẽ lại; OS vẫn có thể trì hoãn (DEC-HSW-022).
 */
class DailyWisdomWidgetProvider : AppWidgetProvider() {

    companion object {
        const val ACTION_ROLLOVER = "vn.dailywisdom.action.ROLLOVER"
        private const val SLACK_MS = 5_000L

        fun refreshAll(context: Context) {
            val mgr = AppWidgetManager.getInstance(context)
            val ids = mgr.getAppWidgetIds(ComponentName(context, DailyWisdomWidgetProvider::class.java))
            for (id in ids) render(context, mgr, id)
            scheduleNextRollover(context, hasWidgets = ids.isNotEmpty())
        }

        private fun rolloverIntent(context: Context): PendingIntent =
            PendingIntent.getBroadcast(
                context, 0,
                Intent(context, DailyWisdomWidgetProvider::class.java).setAction(ACTION_ROLLOVER),
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )

        fun scheduleNextRollover(context: Context, hasWidgets: Boolean) {
            val am = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
            val pi = rolloverIntent(context)
            am.cancel(pi)
            if (!hasWidgets) return
            val snap = WidgetSchedule.load(context) ?: return
            val at = WidgetSchedule.nextRolloverMs(System.currentTimeMillis(), snap) + SLACK_MS
            am.setAndAllowWhileIdle(AlarmManager.RTC, at, pi)
        }

        private fun render(context: Context, mgr: AppWidgetManager, widgetId: Int) {
            val views = RemoteViews(context.packageName, R.layout.widget_daily)
            val snap = WidgetSchedule.load(context)
            val entry = snap?.let { WidgetSchedule.entryFor(System.currentTimeMillis(), it) }

            val minHeight = mgr.getAppWidgetOptions(widgetId)
                .getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT, 110)
            val small = minHeight < 100
            views.setInt(R.id.quote_text, "setMaxLines", if (small) 3 else if (minHeight > 220) 10 else 5)
            views.setViewVisibility(R.id.header, if (small) View.GONE else View.VISIBLE)

            if (entry == null) {
                views.setTextViewText(R.id.quote_text, context.getString(R.string.widget_empty))
                views.setViewVisibility(R.id.author, View.GONE)
                views.setOnClickPendingIntent(
                    R.id.root, HomeWidgetLaunchIntent.getActivity(context, MainActivity::class.java)
                )
            } else {
                views.setTextViewText(R.id.quote_text, entry.text)
                views.setTextViewText(R.id.author, "— ${entry.author}")
                views.setViewVisibility(R.id.author, if (small) View.GONE else View.VISIBLE)
                views.setContentDescription(R.id.root, "${entry.text}. ${entry.author}")
                views.setOnClickPendingIntent(
                    R.id.root,
                    HomeWidgetLaunchIntent.getActivity(
                        context, MainActivity::class.java, Uri.parse("dailywisdom://quote/${entry.id}")
                    ),
                )
            }
            mgr.updateAppWidget(widgetId, views)
        }
    }

    override fun onUpdate(context: Context, mgr: AppWidgetManager, appWidgetIds: IntArray) {
        refreshAll(context)
    }

    override fun onAppWidgetOptionsChanged(context: Context, mgr: AppWidgetManager, id: Int, options: Bundle) {
        refreshAll(context)
    }

    override fun onDisabled(context: Context) {
        scheduleNextRollover(context, hasWidgets = false)
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)
        if (intent.action == ACTION_ROLLOVER) refreshAll(context)
    }
}
