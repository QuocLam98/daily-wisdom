package vn.dailywisdom.daily_wisdom

import android.content.Context
import es.antonborri.home_widget.HomeWidgetPlugin
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Locale
import java.util.TimeZone

/** Một mục lịch do Flutter tính sẵn (lib/background/widget_bridge.dart). */
data class WidgetEntry(
    val date: String,
    val id: String,
    val text: String,
    val lockText: String,
    val author: String,
)

/**
 * Đọc lịch đã tính sẵn và chọn lời dạy theo "ngày hiệu lực" UTC+7.
 * Không cần Flutter engine chạy -> widget tự đổi lời dạy khi app không mở / offline.
 */
object WidgetSchedule {
    private const val KEY = "dw_schedule"
    private const val DAY_MS = 24L * 60 * 60 * 1000

    data class Snapshot(val rolloverMinutes: Int, val offsetMinutes: Int, val entries: List<WidgetEntry>)

    fun load(context: Context): Snapshot? {
        val raw = HomeWidgetPlugin.getData(context).getString(KEY, null) ?: return null
        return try {
            val json = JSONObject(raw)
            val days = json.getJSONArray("days")
            val list = ArrayList<WidgetEntry>(days.length())
            for (i in 0 until days.length()) {
                val d = days.getJSONObject(i)
                list.add(
                    WidgetEntry(
                        date = d.getString("d"),
                        id = d.getString("id"),
                        text = d.getString("t"),
                        lockText = d.optString("l", d.getString("t")),
                        author = d.optString("s", ""),
                    )
                )
            }
            Snapshot(json.optInt("rollover", 0), json.optInt("utcOffsetMinutes", 420), list)
        } catch (e: Exception) {
            null
        }
    }

    private fun shifted(nowMs: Long, s: Snapshot) =
        nowMs + s.offsetMinutes * 60_000L - s.rolloverMinutes * 60_000L

    fun effectiveDate(nowMs: Long, s: Snapshot): String {
        val fmt = SimpleDateFormat("yyyy-MM-dd", Locale.US).apply { timeZone = TimeZone.getTimeZone("UTC") }
        return fmt.format(shifted(nowMs, s))
    }

    /** Đúng ngày; nếu lịch đã hết hạn thì giữ mục hợp lệ gần nhất (không để widget trống). */
    fun entryFor(nowMs: Long, s: Snapshot): WidgetEntry? {
        if (s.entries.isEmpty()) return null
        val today = effectiveDate(nowMs, s)
        return s.entries.firstOrNull { it.date == today }
            ?: s.entries.lastOrNull { it.date <= today }
            ?: s.entries.first()
    }

    /** Thời điểm (epoch ms) lần chuyển ngày kế tiếp. */
    fun nextRolloverMs(nowMs: Long, s: Snapshot): Long {
        val sh = shifted(nowMs, s)
        val nextShifted = (sh / DAY_MS + 1) * DAY_MS // sh > 0 (epoch hiện tại)
        return nextShifted - s.offsetMinutes * 60_000L + s.rolloverMinutes * 60_000L
    }
}
