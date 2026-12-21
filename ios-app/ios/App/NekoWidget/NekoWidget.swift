import WidgetKit
import SwiftUI

/// Summary written by the app (see WidgetBridgePlugin in CapacitorView.swift).
struct Summary: Decodable {
    struct Next: Decodable { let n: String; let a: Int; let day: Int }
    let pro: Bool
    let month: Int
    let bal: Int
    let inc: Int
    let out: Int
    let next: Next?
}

struct Entry: TimelineEntry {
    let date: Date
    let summary: Summary?
}

struct Provider: TimelineProvider {
    static let appGroup = "group.io.github.tomu001.memokanri"

    func load() -> Summary? {
        guard let json = UserDefaults(suiteName: Provider.appGroup)?.string(forKey: "summary"),
              let data = json.data(using: .utf8) else { return nil }
        return try? JSONDecoder().decode(Summary.self, from: data)
    }

    func placeholder(in context: Context) -> Entry {
        Entry(date: Date(), summary: Summary(pro: true, month: 12, bal: 52300, inc: 240000, out: 187700,
                                             next: .init(n: "電気", a: 6200, day: 22)))
    }

    func getSnapshot(in context: Context, completion: @escaping (Entry) -> Void) {
        completion(context.isPreview ? placeholder(in: context) : Entry(date: Date(), summary: load()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        let entry = Entry(date: Date(), summary: load())
        // refresh after midnight so "next payment" stays current
        let next = Calendar.current.startOfDay(for: Date().addingTimeInterval(86400)).addingTimeInterval(60)
        completion(Timeline(entries: [entry], policy: .after(next)))
    }
}

let peach = Color(red: 0.98, green: 0.65, blue: 0.49)
let honey = Color(red: 0.96, green: 0.77, blue: 0.42)
let ink = Color(red: 0.29, green: 0.20, blue: 0.16)

func yen(_ v: Int) -> String {
    let f = NumberFormatter()
    f.numberStyle = .decimal
    return (v < 0 ? "-¥" : "¥") + (f.string(from: NSNumber(value: abs(v))) ?? "\(abs(v))")
}

struct NekoWidgetView: View {
    var entry: Entry
    @Environment(\.widgetFamily) var family

    var body: some View {
        content.widgetBackground(LinearGradient(colors: [peach, honey], startPoint: .topLeading, endPoint: .bottomTrailing))
    }

    @ViewBuilder var content: some View {
        if let s = entry.summary, s.pro {
            HStack(alignment: .center, spacing: 10) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(s.month)月の残り").font(.caption).bold().foregroundColor(.white.opacity(0.9))
                    Text(yen(s.bal)).font(.system(size: family == .systemSmall ? 24 : 30, weight: .bold, design: .rounded))
                        .foregroundColor(.white).minimumScaleFactor(0.6).lineLimit(1)
                    Spacer(minLength: 2)
                    if let n = s.next {
                        Text("次の支払い").font(.caption2).foregroundColor(.white.opacity(0.9))
                        Text("\(n.day)日 \(n.n)").font(.footnote).bold().foregroundColor(.white).lineLimit(1)
                        if n.a > 0 { Text(yen(n.a)).font(.caption).foregroundColor(.white) }
                    } else {
                        Text("今月の支払日はもうありません").font(.caption2).foregroundColor(.white).lineLimit(2)
                    }
                }
                if family != .systemSmall {
                    Spacer()
                    Image("Cat").resizable().scaledToFit().frame(width: 84, height: 84).clipShape(Circle())
                        .overlay(Circle().stroke(Color.white, lineWidth: 3))
                }
            }
        } else {
            VStack(spacing: 6) {
                Image("Cat").resizable().scaledToFit().frame(width: 52, height: 52).clipShape(Circle())
                Text(entry.summary == nil ? "アプリを開くと表示されます" : "ウィジェットは全機能（800円）で使えます")
                    .font(.caption).bold().foregroundColor(ink).multilineTextAlignment(.center)
            }
        }
    }
}

extension View {
    @ViewBuilder func widgetBackground(_ bg: some View) -> some View {
        if #available(iOSApplicationExtension 17.0, *) {
            self.containerBackground(for: .widget) { bg }
        } else {
            self.padding().background(bg)
        }
    }
}

@main
struct NekoWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "NekoWidget", provider: Provider()) { entry in
            NekoWidgetView(entry: entry)
        }
        .configurationDisplayName("ねこの支払いメモ")
        .description("今月の残りと、次の支払日を表示します。")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}
