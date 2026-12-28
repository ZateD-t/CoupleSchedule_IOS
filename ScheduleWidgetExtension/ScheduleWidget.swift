import WidgetKit
import SwiftUI
import AppIntents

struct ScheduleEntry: TimelineEntry {
    let date: Date
    let dayTitle: String
    let myName: String
    let herName: String
    let myText: String
    let herText: String
    let offset: Int
    let controlColor: Color
    let controlTextColor: Color
    let normalBg: Color
    let normalText: Color
    let pastText: Color
    let myBgPath: String
    let herBgPath: String
    let panelColor: Color
}

struct ShiftDayIntent: AppIntent {
    static var title: LocalizedStringResource = "Сдвинуть день"
    @Parameter(title: "Delta") var delta: Int

    init() { self.delta = 1 }
    init(delta: Int) { self.delta = delta }

    func perform() async throws -> some IntentResult {
        let store = ScheduleStore.shared
        store.setOffset(store.getOffset() + delta)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct ResetTodayIntent: AppIntent {
    static var title: LocalizedStringResource = "К текущему дню"

    func perform() async throws -> some IntentResult {
        ScheduleStore.shared.setOffset(0)
        WidgetCenter.shared.reloadAllTimelines()
        return .result()
    }
}

struct ScheduleProvider: TimelineProvider {
    func placeholder(in context: Context) -> ScheduleEntry {
        makeEntry(offset: 0, date: .now)
    }

    func getSnapshot(in context: Context, completion: @escaping (ScheduleEntry) -> Void) {
        let offset = ScheduleStore.shared.getOffset()
        completion(makeEntry(offset: offset, date: .now))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<ScheduleEntry>) -> Void) {
        let store = ScheduleStore.shared
        let currentOffset = store.getOffset()
        var entries: [ScheduleEntry] = []
        let calendar = Calendar.current
        let now = Date()

        for hourStep in stride(from: 0, through: 72, by: 6) {
            let date = calendar.date(byAdding: .hour, value: hourStep, to: now)!
            let entryOffset: Int
            if currentOffset == 0 {
                let dayDiff = calendar.dateComponents(
                    [.day],
                    from: calendar.startOfDay(for: now),
                    to: calendar.startOfDay(for: date)
                ).day ?? 0
                entryOffset = dayDiff
            } else {
                entryOffset = currentOffset
            }
            entries.append(makeEntry(offset: entryOffset, date: date))
        }

        let timeline = Timeline(entries: entries, policy: .atEnd)
        completion(timeline)
    }

    private func makeEntry(offset: Int, date: Date) -> ScheduleEntry {
        let store = ScheduleStore.shared
        let todayIndex = store.todayDayIndex(for: date)
        let selectedIndex = ((todayIndex + offset) % 7 + 7) % 7
        let day = store.days[selectedIndex]
        let weekType = store.getWeekTypeForOffset(offset)
        let myList = store.sortLessons(store.filterForWeek(store.loadMy()[day] ?? [], weekType: weekType))
        let herList = store.sortLessons(store.filterForWeek(store.loadHer()[day] ?? [], weekType: weekType))

        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM"
        let dateStr = formatter.string(from: date)
        let title = offset == 0 ? "\(day), \(dateStr) • сегодня" : "\(day), \(dateStr)"

        let nowMin = store.nowMinutes(for: date)
        let isToday = offset == 0

        let myPrepared = prepareList(myList, nowMin: nowMin, isToday: isToday)
        let herPrepared = prepareList(herList, nowMin: nowMin, isToday: isToday)

        let myNearest = store.findNearestLesson(myPrepared, nowMinutes: nowMin)
        let herNearest = store.findNearestLesson(herPrepared, nowMinutes: nowMin)

        let white = store.isWhiteLessonStyle()
        let normalText: Color = white ? Color(red: 0.12, green: 0.12, blue: 0.12) : .white
        let pastText: Color = white ? Color(red: 0.12, green: 0.12, blue: 0.12).opacity(0.6) : Color.white.opacity(0.6)
        let normalBg = Color(uiColor: store.getLessonBgColor())

        let ctrl = store.getControlColor()
        let ctrlText = store.getControlTextColor()

        return ScheduleEntry(
            date: date,
            dayTitle: title,
            myName: store.getMyName(),
            herName: store.getHerName(),
            myText: formatList(
                myPrepared,
                highlight: isToday ? myNearest.index : nil,
                isNow: isToday && myNearest.isNow,
                nowMinutes: nowMin,
                isToday: isToday
            ),
            herText: formatList(
                herPrepared,
                highlight: isToday ? herNearest.index : nil,
                isNow: isToday && herNearest.isNow,
                nowMinutes: nowMin,
                isToday: isToday
            ),
            offset: offset,
            controlColor: Color(uiColor: ctrl),
            controlTextColor: Color(uiColor: ctrlText),
            normalBg: normalBg,
            normalText: normalText,
            pastText: pastText,
            myBgPath: store.getMyBgPath() ?? "",
            herBgPath: store.getHerBgPath() ?? "",
            panelColor: Color(uiColor: store.getPanelColor())
        )
    }

    private func prepareList(_ list: [Lesson], nowMin: Int, isToday: Bool) -> [Lesson] {
        if !isToday || list.count <= 3 { return list }
        let store = ScheduleStore.shared
        let nonPast = list.filter { lesson in
            let parts = lesson.timeRange.components(separatedBy: CharacterSet(charactersIn: "–-—"))
            guard let start = store.parseTimeToMinutes(parts.first ?? "") else { return true }
            let end = parts.count > 1 ? (store.parseTimeToMinutes(parts[1]) ?? start) : start
            return nowMin <= end
        }
        return nonPast.isEmpty ? list : nonPast
    }

    private func formatList(_ list: [Lesson], highlight: Int?, isNow: Bool, nowMinutes: Int, isToday: Bool) -> String {
        if list.isEmpty { return "Нет пар 🎉" }
        let store = ScheduleStore.shared
        return list.enumerated().map { index, lesson in
            let time = lesson.timeRange.isEmpty ? "" : "\(lesson.timeRange)\n"
            let prefix: String
            let parts = lesson.timeRange.components(separatedBy: CharacterSet(charactersIn: "–-—"))
            let start = store.parseTimeToMinutes(parts.first ?? "")
            let end = parts.count > 1 ? (store.parseTimeToMinutes(parts[1]) ?? start) : start
            let isPast = isToday && end != nil && nowMinutes > end!
            let isHighlighted = isToday && highlight == index && !isPast

            if isHighlighted {
                prefix = isNow ? "▶ [В процессе] " : "▶ [Скоро] "
            } else {
                prefix = "• "
            }
            return "\(prefix)\(time)\(lesson.subject)"
        }.joined(separator: "\n")
    }
}

struct ScheduleWidgetEntryView: View {
    var entry: ScheduleEntry

    var body: some View {
        VStack(spacing: 5) {
            HStack(spacing: 4) {
                Button(intent: ShiftDayIntent(delta: -1)) {
                    Text("◀")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(entry.controlTextColor)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(entry.controlColor)
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)

                Text(entry.dayTitle)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity)

                Button(intent: ShiftDayIntent(delta: 1)) {
                    Text("▶")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(entry.controlTextColor)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(entry.controlColor)
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)

                Button(intent: ResetTodayIntent()) {
                    Text("К текущему дню")
                        .font(.system(size: 8, weight: .bold))
                        .foregroundColor(entry.offset == 0 ? entry.controlTextColor.opacity(0.45) : entry.controlTextColor)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 4)
                        .background(entry.controlColor.opacity(entry.offset == 0 ? 0.45 : 1.0))
                        .cornerRadius(6)
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 5) {
                panel(
                    title: entry.myName,
                    text: entry.myText,
                    bgPath: entry.myBgPath
                )
                panel(
                    title: entry.herName,
                    text: entry.herText,
                    bgPath: entry.herBgPath
                )
            }
        }
        .padding(7)
        .background(Color(red: 0.07, green: 0.07, blue: 0.07))
    }

    private func panel(title: String, text: String, bgPath: String) -> some View {
        ZStack {
            if let uiImage = UIImage(contentsOfFile: bgPath) {
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .clipped()
                Color.black.opacity(0.35)
            } else {
                entry.panelColor
            }

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                Text(text)
                    .font(.system(size: 9))
                    .foregroundColor(entry.normalText)
                    .lineLimit(10)
                Spacer(minLength: 0)
            }
            .padding(6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .cornerRadius(10)
        .clipped()
    }
}

@main
struct ScheduleWidget: Widget {
    let kind: String = "ScheduleWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: ScheduleProvider()) { entry in
            if #available(iOSApplicationExtension 17.0, *) {
                ScheduleWidgetEntryView(entry: entry)
                    .containerBackground(for: .widget) {
                        Color(red: 0.07, green: 0.07, blue: 0.07)
                    }
            } else {
                ScheduleWidgetEntryView(entry: entry)
            }
        }
        .configurationDisplayName("Расписание пары")
        .description("Расписание парня и девушки")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}
