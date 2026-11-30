import SwiftUI
import WidgetKit

private let appGroupId = "group.com.nano71.glutassistantn"

struct WidgetCourse: Identifiable {
  let id = UUID()
  let name: String
  let location: String
  let range: String
}

struct GlutEntry: TimelineEntry {
  let date: Date
  let title: String
  let message: String
  let courses: [WidgetCourse]

  static let preview = GlutEntry(
    date: Date(),
    title: "今天的课表",
    message: "还有 3 节~",
    courses: [
      WidgetCourse(name: "高等数学(A)", location: "A205J", range: "1–2"),
      WidgetCourse(name: "大学英语", location: "教学楼 3-201", range: "3–4"),
      WidgetCourse(name: "程序设计基础", location: "实验楼 B404", range: "5–6")
    ]
  )

  static let empty = GlutEntry(
    date: Date(),
    title: "桂工助手",
    message: "打开 App 同步课表",
    courses: []
  )
}

struct GlutProvider: TimelineProvider {
  func placeholder(in context: Context) -> GlutEntry { .preview }

  func getSnapshot(in context: Context, completion: @escaping (GlutEntry) -> Void) {
    completion(context.isPreview ? .preview : GlutProvider.loadEntry())
  }

  func getTimeline(in context: Context, completion: @escaping (Timeline<GlutEntry>) -> Void) {
    let entry = GlutProvider.loadEntry()
    // Ask WidgetKit to refresh soon; the system decides the real cadence.
    let next = Calendar.current.date(byAdding: .minute, value: 30, to: Date()) ?? Date().addingTimeInterval(1800)
    completion(Timeline(entries: [entry], policy: .after(next)))
  }

  static func loadEntry() -> GlutEntry {
    guard let defaults = UserDefaults(suiteName: appGroupId) else { return .empty }

    let title = defaults.string(forKey: "title") ?? ""
    let message = defaults.string(forKey: "message") ?? ""
    let today = parseCourses(defaults.string(forKey: "todaySchedule"))
    let tomorrow = parseCourses(defaults.string(forKey: "tomorrowSchedule"))
    let courses = today.isEmpty ? tomorrow : today
    let displayTitle = title.isEmpty ? (today.isEmpty ? "桂工助手" : "今天的课表") : title

    if courses.isEmpty {
      return GlutEntry(
        date: Date(),
        title: displayTitle,
        message: message.isEmpty ? "今天没课，好好休息~" : message,
        courses: []
      )
    }

    let displayMessage = message.isEmpty ? "还有 \(courses.count) 节~" : message
    return GlutEntry(date: Date(), title: displayTitle, message: displayMessage, courses: courses)
  }

  /// home_widget stores `{"value":[["课程","地点","节次"], ...]}`.
  static func parseCourses(_ raw: String?) -> [WidgetCourse] {
    guard
      let raw,
      let data = raw.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: data),
      let dictionary = object as? [String: Any],
      let rows = dictionary["value"] as? [[String]]
    else { return [] }

    struct Key: Hashable {
      let name: String
      let location: String
    }

    var order: [Key] = []
    var grouped: [Key: [Int]] = [:]
    for row in rows where row.count >= 3 {
      guard let index = Int(row[2]) else { continue }
      let key = Key(name: row[0], location: row[1])
      if grouped[key] == nil { order.append(key) }
      grouped[key, default: []].append(index)
    }

    var result: [WidgetCourse] = []
    for key in order {
      let indexes = Array(Set(grouped[key] ?? [])).sorted()
      var start = 0
      while start < indexes.count {
        var end = start
        while end + 1 < indexes.count && indexes[end + 1] == indexes[end] + 1 && end - start < 2 {
          end += 1
        }
        let range = end == start ? "\(indexes[start])" : "\(indexes[start])–\(indexes[end])"
        result.append(WidgetCourse(name: key.name, location: key.location, range: range))
        start = end + 1
      }
      if result.count >= 3 { break }
    }
    return Array(result.prefix(3))
  }
}

struct GlutWidgetEntryView: View {
  @Environment(\.widgetFamily) private var family
  var entry: GlutEntry

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(alignment: .firstTextBaseline, spacing: 6) {
        Text(entry.title)
          .font(.system(size: 12, weight: .medium))
          .foregroundStyle(.secondary)
          .lineLimit(1)
        Spacer(minLength: 0)
        Image(systemName: "graduationcap.fill")
          .font(.system(size: 12, weight: .semibold))
          .foregroundStyle(Color.accentColor)
      }

      Text(entry.message)
        .font(.system(size: family == .systemSmall ? 19 : 22, weight: .bold, design: .rounded))
        .foregroundStyle(.primary)
        .lineLimit(1)
        .minimumScaleFactor(0.75)

      if entry.courses.isEmpty {
        Spacer(minLength: 0)
        Text("添加桌面组件后，打开 App 即可自动同步")
          .font(.system(size: 11))
          .foregroundStyle(.secondary)
          .lineLimit(2)
      } else {
        VStack(spacing: 5) {
          ForEach(entry.courses.prefix(family == .systemSmall ? 2 : 3)) { course in
            HStack(spacing: 6) {
              Text(course.range)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(.white)
                .padding(.horizontal, 6)
                .padding(.vertical, 3)
                .background(
                  LinearGradient(
                    colors: [Color(red: 0.10, green: 0.78, blue: 0.68), Color(red: 0.10, green: 0.36, blue: 0.86)],
                    startPoint: .leading,
                    endPoint: .trailing
                  ),
                  in: Capsule()
                )
              Text(course.name)
                .font(.system(size: 12, weight: .medium))
                .lineLimit(1)
              Spacer(minLength: 2)
              Text(course.location)
                .font(.system(size: 10))
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .layoutPriority(-1)
            }
          }
        }
      }
      Spacer(minLength: 0)
    }
    .padding(14)
    .widgetBackground(Color("WidgetBackground"))
    .widgetURL(URL(string: "glutassistantn://widget"))
  }
}

private extension View {
  @ViewBuilder
  func widgetBackground(_ color: Color) -> some View {
    if #available(iOSApplicationExtension 17.0, *) {
      containerBackground(for: .widget) { color }
    } else {
      background(color)
    }
  }
}

@main
struct GlutWidgetBundle: WidgetBundle {
  var body: some Widget {
    GlutWidget()
  }
}

struct GlutWidget: Widget {
  let kind = "GlutWidget"

  var body: some WidgetConfiguration {
    StaticConfiguration(kind: kind, provider: GlutProvider()) { entry in
      GlutWidgetEntryView(entry: entry)
    }
    .configurationDisplayName("桂工课表")
    .description("在桌面查看今天或明天的课程。")
    .supportedFamilies([.systemSmall, .systemMedium])
  }
}
