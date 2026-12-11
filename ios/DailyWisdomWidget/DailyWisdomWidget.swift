import SwiftUI
import WidgetKit

// Widget Extension "DailyWisdomWidget".
// Đọc lịch 366 ngày do Flutter ghi vào App Group (lib/background/widget_bridge.dart)
// và dựng timeline theo từng lần chuyển ngày -> tự đổi lời dạy khi app không chạy / offline.

private let appGroupId = "group.vn.dailywisdom"
private let scheduleKey = "dw_schedule"

struct DayItem: Decodable {
    let d: String
    let id: String
    let t: String
    let l: String?
    let i: String?
    let s: String?
}

struct ScheduleData: Decodable {
    let rollover: Int
    let utcOffsetMinutes: Int
    let days: [DayItem]
}

struct QuoteEntry: TimelineEntry {
    let date: Date
    let item: DayItem?
}

enum ScheduleStore {
    static func load() -> ScheduleData? {
        guard let raw = UserDefaults(suiteName: appGroupId)?.string(forKey: scheduleKey),
              let data = raw.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(ScheduleData.self, from: data)
    }

    private static func shifted(_ date: Date, _ s: ScheduleData) -> Date {
        date.addingTimeInterval(TimeInterval((s.utcOffsetMinutes - s.rollover) * 60))
    }

    private static let fmt: DateFormatter = {
        let f = DateFormatter()
        f.calendar = Calendar(identifier: .gregorian)
        f.locale = Locale(identifier: "en_US_POSIX")
        f.timeZone = TimeZone(secondsFromGMT: 0)
        f.dateFormat = "yyyy-MM-dd"
        return f
    }()

    static func item(at date: Date, _ s: ScheduleData) -> DayItem? {
        let key = fmt.string(from: shifted(date, s))
        return s.days.first { $0.d == key } ?? s.days.last { $0.d <= key } ?? s.days.first
    }

    /// Thời điểm chuyển ngày kế tiếp sau [date].
    static func nextRollover(after date: Date, _ s: ScheduleData) -> Date {
        let sh = shifted(date, s).timeIntervalSince1970
        let next = (floor(sh / 86_400) + 1) * 86_400
        return Date(timeIntervalSince1970: next - TimeInterval((s.utcOffsetMinutes - s.rollover) * 60))
    }
}

struct Provider: TimelineProvider {
    func placeholder(in context: Context) -> QuoteEntry {
        QuoteEntry(date: Date(), item: DayItem(d: "", id: "", t: "Mỗi ngày một lời dạy", l: nil, i: nil, s: nil))
    }

    func getSnapshot(in context: Context, completion: @escaping (QuoteEntry) -> Void) {
        let s = ScheduleStore.load()
        completion(QuoteEntry(date: Date(), item: s.flatMap { ScheduleStore.item(at: Date(), $0) }))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<QuoteEntry>) -> Void) {
        let now = Date()
        guard let s = ScheduleStore.load() else {
            completion(Timeline(entries: [QuoteEntry(date: now, item: nil)], policy: .after(now.addingTimeInterval(3600))))
            return
        }
        // Hôm nay + 7 lần chuyển ngày kế tiếp; OS quyết định thời điểm thực tế (DEC-HSW-022).
        var entries = [QuoteEntry(date: now, item: ScheduleStore.item(at: now, s))]
        var t = now
        for _ in 0..<7 {
            t = ScheduleStore.nextRollover(after: t, s).addingTimeInterval(1)
            entries.append(QuoteEntry(date: t, item: ScheduleStore.item(at: t, s)))
        }
        completion(Timeline(entries: entries, policy: .atEnd))
    }
}

struct DailyWisdomWidgetView: View {
    @Environment(\.widgetFamily) var family
    let entry: QuoteEntry

    private var url: URL? {
        // "homeWidget" query để plugin home_widget nhận diện lần tap (widgetClicked).
        guard let id = entry.item?.id, !id.isEmpty else { return URL(string: "dailywisdom://open?homeWidget") }
        return URL(string: "dailywisdom://quote/\(id)?homeWidget")
    }

    var body: some View {
        Group {
            switch family {
            case .accessoryInline:
                Text(entry.item?.i ?? entry.item?.l ?? "Lời Bác Mỗi Ngày")
            case .accessoryRectangular:
                VStack(alignment: .leading, spacing: 2) {
                    Text("Lời Bác Mỗi Ngày").font(.caption2).bold()
                    Text(entry.item?.l ?? entry.item?.t ?? "Mở ứng dụng để tải lời dạy")
                        .font(.caption).lineLimit(3)
                }
            default:
                VStack(alignment: .leading, spacing: 6) {
                    if family != .systemSmall {
                        Text("LỜI BÁC MỖI NGÀY").font(.caption2).bold().foregroundColor(.red)
                    }
                    Text(entry.item?.t ?? "Mở ứng dụng để tải lời dạy hôm nay")
                        .font(family == .systemLarge ? .title3 : .body)
                        .lineLimit(family == .systemSmall ? 5 : (family == .systemLarge ? 12 : 4))
                        .minimumScaleFactor(0.8)
                    Spacer(minLength: 0)
                    if family != .systemSmall, let a = entry.item?.s {
                        Text("— \(a)").font(.caption).foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .trailing)
                    }
                }
            }
        }
        .widgetURL(url)
        .modifier(WidgetBackground())
    }
}

private struct WidgetBackground: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            content.containerBackground(for: .widget) { Color(UIColor.systemBackground) }
        } else {
            content.padding()
        }
    }
}

@main
struct DailyWisdomWidget: Widget {
    let kind = "DailyWisdomWidget"

    private var families: [WidgetFamily] {
        var f: [WidgetFamily] = [.systemSmall, .systemMedium, .systemLarge]
        if #available(iOSApplicationExtension 16.0, *) {
            f += [.accessoryRectangular, .accessoryInline]
        }
        return f
    }

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: Provider()) { entry in
            DailyWisdomWidgetView(entry: entry)
        }
        .configurationDisplayName("Lời Bác Mỗi Ngày")
        .description("Một lời dạy mỗi ngày, đọc được khi không có mạng.")
        .supportedFamilies(families)
    }
}
