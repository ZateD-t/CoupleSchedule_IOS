import Foundation
import CoreXLSX

final class ScheduleParser {
    struct ParseResult {
        let my: [String: [Lesson]]
        let her: [String: [Lesson]]
    }

    static func parse(url: URL) throws -> ParseResult {
        let file = try XLSXFile(filepath: url.path)
        let sharedStrings = try file.parseSharedStrings()
        guard let worksheet = try file.parseWorksheet(at: "xl/worksheets/sheet1.xml") else {
            throw NSError(domain: "Parse", code: -1, userInfo: [NSLocalizedDescriptionKey: "Нет листа sheet1.xml"])
        }

        var rows: [[String]] = []
        for row in worksheet.data?.rows ?? [] {
            var values: [String] = []
            for cell in row.cells {
                let colIndex = columnIndex(from: cell.reference.column)
                while values.count <= colIndex { values.append("") }
                var text = cell.stringValue(sharedStrings) ?? cell.value ?? ""
                if cell.type == nil, let d = Double(text) {
                    let frac = d - floor(d)
                    if frac > 0.0001 && frac < 0.9999 {
                        let total = Int((frac * 24 * 60).rounded())
                        text = String(format: "%02d:%02d", (total / 60) % 24, total % 60)
                    }
                }
                values[colIndex] = text
            }
            rows.append(values)
        }

        var my: [String: [Lesson]] = [:]
        var her: [String: [Lesson]] = [:]
        var currentWeek = "all"
        var currentDay: String? = nil
        var seenDen = false
        var seenNum = false
        let store = ScheduleStore.shared

        for row in rows {
            if row.allSatisfy({ $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }) { continue }
            let colA = row[safe: 0]?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""

            if let day = store.normalizeDay(colA) {
                currentDay = day
            } else if !colA.isEmpty {
                let lower = colA.lowercased()
                let isDen = lower.contains("знам") || (lower.contains("чет") && !lower.contains("нечет") && !lower.contains("нечёт"))
                let isNum = lower.contains("числ") || lower.contains("нечет") || lower.contains("нечёт")

                if isDen {
                    if seenDen && !seenNum {
                        currentWeek = "num"
                        seenNum = true
                    } else {
                        currentWeek = "den"
                        seenDen = true
                    }
                } else if isNum {
                    currentWeek = "num"
                    seenNum = true
                } else if lower.contains("кажд") || lower.contains("всегд") || lower.contains("общ") {
                    currentWeek = "all"
                }
                currentDay = nil
                continue
            }

            guard let day = currentDay else { continue }

            let myStart = row[safe: 1] ?? ""
            let myEnd = row[safe: 2] ?? ""
            let mySubj = row[safe: 3] ?? ""

            let herStart = row[safe: 4] ?? ""
            let herEnd = row[safe: 5] ?? ""
            let herSubj = row[safe: 6] ?? ""

            func isPlaceholder(_ s: String) -> Bool {
                let t = s.trimmingCharacters(in: .whitespacesAndNewlines)
                return t.isEmpty || t == "-" || t == "—" || t == "–"
            }

            if !isPlaceholder(mySubj) {
                my[day, default: []].append(
                    Lesson(weekType: currentWeek, timeRange: store.formatTimeRange(myStart, myEnd), subject: mySubj)
                )
            }
            if !isPlaceholder(herSubj) {
                her[day, default: []].append(
                    Lesson(weekType: currentWeek, timeRange: store.formatTimeRange(herStart, herEnd), subject: herSubj)
                )
            }
        }

        return ParseResult(my: my, her: her)
    }

    private static func columnIndex(from column: Column) -> Int {
        var result = 0
        for scalar in column.value.unicodeScalars {
            result = result * 26 + Int(scalar.value - 64)
        }
        return result - 1
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
