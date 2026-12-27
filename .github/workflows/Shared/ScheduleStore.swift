import Foundation
import UIKit

struct Lesson: Codable, Hashable {
    let weekType: String   // "all", "num", "den"
    let timeRange: String  // "08:30–10:00"
    let subject: String
}

final class ScheduleStore {
    static let shared = ScheduleStore()
    static let appGroup = "group.com.coupleschedule.app"

    let days = ["Пн", "Вт", "Ср", "Чт", "Пт", "Сб", "Вс"]

    static let controlColorNames = [
        "Тёмно-серый", "Синий", "Розовый", "Зелёный", "Фиолетовый", "Оранжевый"
    ]
    static let controlColors: [UIColor] = [
        UIColor(red: 0.20, green: 0.20, blue: 0.20, alpha: 1),
        UIColor(red: 0.13, green: 0.59, blue: 0.95, alpha: 1),
        UIColor(red: 0.91, green: 0.12, blue: 0.39, alpha: 1),
        UIColor(red: 0.30, green: 0.69, blue: 0.31, alpha: 1),
        UIColor(red: 0.61, green: 0.15, blue: 0.69, alpha: 1),
        UIColor(red: 1.00, green: 0.60, blue: 0.00, alpha: 1)
    ]

    static let lessonColorNames = [
        "Тёмный", "Синий", "Розовый", "Зелёный", "Фиолетовый", "Белый"
    ]

    private var defaults: UserDefaults {
        UserDefaults(suiteName: Self.appGroup) ?? .standard
    }

    private init() {}

    // MARK: - Имена и онбординг

    func getMyName() -> String {
        let v = defaults.string(forKey: "my_name") ?? ""
        return v.isEmpty ? "Парень" : v
    }

    func getHerName() -> String {
        let v = defaults.string(forKey: "her_name") ?? ""
        return v.isEmpty ? "Девушка" : v
    }

    func setNames(my: String, her: String) {
        defaults.set(my, forKey: "my_name")
        defaults.set(her, forKey: "her_name")
    }

    func isOnboarded() -> Bool {
        defaults.bool(forKey: "onboarded")
    }

    func setOnboarded(_ value: Bool) {
        defaults.set(value, forKey: "onboarded")
    }

    // MARK: - Настройки цветов и фонов

    func isDarkTheme() -> Bool {
        if defaults.object(forKey: "dark_theme") == nil { return true }
        return defaults.bool(forKey: "dark_theme")
    }

    func getMyBgPath() -> String? {
        defaults.string(forKey: "my_bg_path")
    }

    func getHerBgPath() -> String? {
        defaults.string(forKey: "her_bg_path")
    }

    func getControlColorIndex() -> Int {
        defaults.integer(forKey: "control_color_index")
    }

    func getControlColor() -> UIColor {
        let idx = getControlColorIndex().clamped(to: 0...(Self.controlColors.count - 1))
        return Self.controlColors[idx]
    }

    func getControlTextColor() -> UIColor {
        let c = getControlColor()
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        c.getRed(&r, green: &g, blue: &b, alpha: &a)
        let luminance = 0.2126 * r + 0.7152 * g + 0.0722 * b
        return luminance > 0.5 ? UIColor.black : UIColor.white
    }

    func getLessonColorIndex() -> Int {
        defaults.integer(forKey: "lesson_color_index")
    }

    func isWhiteLessonStyle() -> Bool {
        getLessonColorIndex() == 5
    }

    func getLessonBgColor() -> UIColor {
        switch getLessonColorIndex() {
        case 1: return UIColor(red: 0.12, green: 0.23, blue: 0.37, alpha: 0.85)
        case 2: return UIColor(red: 0.35, green: 0.12, blue: 0.23, alpha: 0.85)
        case 3: return UIColor(red: 0.12, green: 0.29, blue: 0.16, alpha: 0.85)
        case 4: return UIColor(red: 0.23, green: 0.12, blue: 0.35, alpha: 0.85)
        case 5: return UIColor(red: 0.96, green: 0.96, blue: 0.96, alpha: 1.0)
        default: return UIColor(red: 0.11, green: 0.11, blue: 0.11, alpha: 0.85)
        }
    }

    func getLessonTextColor() -> UIColor {
        isWhiteLessonStyle()
            ? UIColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)
            : UIColor.white
    }

    func getLessonPastTextColor() -> UIColor {
        isWhiteLessonStyle()
            ? UIColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 0.6)
            : UIColor.white.withAlphaComponent(0.6)
    }

    func getPanelColor() -> UIColor {
        UIColor(red: 0.12, green: 0.12, blue: 0.12, alpha: 1.0)
    }

    // MARK: - Дни и недели

    func normalizeDay(_ raw: String) -> String? {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if s.hasPrefix("пн") || s.hasPrefix("пон") { return "Пн" }
        if s.hasPrefix("вт") || s.hasPrefix("вто") { return "Вт" }
        if s.hasPrefix("ср") || s.hasPrefix("сре") { return "Ср" }
        if s.hasPrefix("чт") || s.hasPrefix("чет") { return "Чт" }
        if s.hasPrefix("пт") || s.hasPrefix("пят") { return "Пт" }
        if s.hasPrefix("сб") || s.hasPrefix("суб") { return "Сб" }
        if s.hasPrefix("вс") || s.hasPrefix("вос") { return "Вс" }
        return nil
    }

    func normalizeWeek(_ raw: String) -> String {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if s.isEmpty || s.contains("кажд") || s.contains("все") || s == "*" { return "all" }
        if s.hasPrefix("числ") || s.contains("нечет") || s.contains("нечёт") || s == "1" || s == "odd" { return "num" }
        if s.hasPrefix("знам") || (s.contains("чет") && !s.contains("нечет") && !s.contains("нечёт")) || s == "2" || s == "even" { return "den" }
        return "all"
    }

    func cleanTime(_ raw: String) -> String {
        let t = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if t.isEmpty { return "" }
        if let d = Double(t), d >= 0, d < 1 {
            let total = Int((d * 24 * 60).rounded())
            return String(format: "%02d:%02d", (total / 60) % 24, total % 60)
        }
        if let range = t.range(of: #"\d{1,2}:\d{2}"#, options: .regularExpression) {
            let part = String(t[range])
            let comps = part.split(separator: ":")
            if comps.count == 2, let h = Int(comps[0]), let m = Int(comps[1]) {
                return String(format: "%02d:%02d", h, m)
            }
        }
        return t
    }

    func formatTimeRange(_ start: String, _ end: String) -> String {
        let s = cleanTime(start)
        let e = cleanTime(end)
        if s == "00:00" && (e == "23:59" || e == "00:00" || e.isEmpty) { return "" }
        if !s.isEmpty && !e.isEmpty { return "\(s)–\(e)" }
        if !s.isEmpty { return s }
        if !e.isEmpty { return e }
        return ""
    }

    // Числитель и знаменатель поменяны местами:
    // чётная неделя -> "den", нечётная -> "num"
    func getWeekTypeForOffset(_ offset: Int) -> String {
        let epochDay = Int(Date().timeIntervalSince1970 / 86_400) + offset
        let weekIndex = (epochDay + 3) / 7
        return weekIndex % 2 == 0 ? "den" : "num"
    }

    func weekTypeLabel(_ type: String) -> String {
        type == "den" ? "Знамен." : "Числит."
    }

    func filterForWeek(_ list: [Lesson], weekType: String) -> [Lesson] {
        list.filter { $0.weekType == "all" || $0.weekType == weekType }
    }

    // MARK: - Сохранение расписания

    func save(my: [String: [Lesson]], her: [String: [Lesson]]) {
        let root: [String: Any] = ["my": my, "her": her]
        if let data = try? JSONSerialization.data(withJSONObject: root),
           let str = String(data: data, encoding: .utf8) {
            defaults.set(str, forKey: "schedule_json")
        }
    }

    func loadMy() -> [String: [Lesson]] { loadMap(key: "my") }
    func loadHer() -> [String: [Lesson]] { loadMap(key: "her") }

    private func loadMap(key: String) -> [String: [Lesson]] {
        guard let str = defaults.string(forKey: "schedule_json"),
              let data = str.data(using: .utf8),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let obj = root[key] as? [String: [[String: String]]] else { return [:] }
        var result: [String: [Lesson]] = [:]
        for (day, arr) in obj {
            result[day] = arr.compactMap { dict in
                guard let week = dict["weekType"],
                      let time = dict["timeRange"],
                      let subj = dict["subject"] else { return nil }
                return Lesson(weekType: week, timeRange: time, subject: subj)
            }
        }
        return result
    }

    // MARK: - Смещение дня в виджете

    func getOffset() -> Int {
        defaults.integer(forKey: "widget_day_offset")
    }

    func setOffset(_ offset: Int) {
        defaults.set(offset, forKey: "widget_day_offset")
    }

    // MARK: - Дата и время

    func todayDayIndex(for date: Date = Date()) -> Int {
        let weekday = Calendar.current.component(.weekday, from: date)
        return (weekday + 5) % 7
    }

    func nowMinutes(for date: Date = Date()) -> Int {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        return (comps.hour ?? 0) * 60 + (comps.minute ?? 0)
    }

    func parseTimeToMinutes(_ t: String) -> Int? {
        guard let m = t.range(of: #"(\d{1,2}):(\d{2})"#, options: .regularExpression) else { return nil }
        let part = String(t[m])
        let comps = part.split(separator: ":")
        guard comps.count == 2,
              let h = Int(comps[0]),
              let min = Int(comps[1]) else { return nil }
        return h * 60 + min
    }

    func sortLessons(_ list: [Lesson]) -> [Lesson] {
        list.sorted { a, b in
            let aStart = a.timeRange
                .components(separatedBy: CharacterSet(charactersIn: "–-—"))
                .first ?? ""
            let bStart = b.timeRange
                .components(separatedBy: CharacterSet(charactersIn: "–-—"))
                .first ?? ""
            let am = parseTimeToMinutes(aStart) ?? Int.max
            let bm = parseTimeToMinutes(bStart) ?? Int.max
            return am < bm
        }
    }

    func findNearestLesson(_ list: [Lesson], nowMinutes: Int) -> (index: Int?, isNow: Bool) {
        if list.isEmpty { return (nil, false) }

        var activeIdx: Int? = nil
        var nextIdx: Int? = nil
        var nextStart = Int.max

        for (i, lesson) in list.enumerated() {
            if lesson.timeRange.isEmpty { continue }
            let parts = lesson.timeRange.components(separatedBy: CharacterSet(charactersIn: "–-—"))
            guard let start = parseTimeToMinutes(parts.first ?? "") else { continue }
            let end = parts.count > 1 ? (parseTimeToMinutes(parts[1]) ?? start) : start

            if nowMinutes >= start && nowMinutes <= end {
                activeIdx = i
                break
            }
            if start > nowMinutes && start < nextStart {
                nextStart = start
                nextIdx = i
            }
        }

        if let activeIdx { return (activeIdx, true) }
        if let nextIdx { return (nextIdx, false) }
        return (nil, false)
    }
}

extension Int {
    func clamped(to range: ClosedRange<Int>) -> Int {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
