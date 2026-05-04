import Foundation

/// State for the History filter sheet. A separate observable so the sheet
/// can mutate filters live while the underlying list rebuilds.
@Observable
final class HistoryFilterModel {
    var query: String = ""
    var severityRange: ClosedRange<Int> = 1...10
    var fromDate: Date? = nil
    var toDate: Date? = nil
    var selectedTags: Set<String> = []
    var sort: Sort = .newestFirst

    enum Sort: String, CaseIterable, Identifiable {
        case newestFirst = "Newest first"
        case oldestFirst = "Oldest first"
        case severityHigh = "Severity (high → low)"
        case severityLow = "Severity (low → high)"
        var id: String { rawValue }
    }

    var isActive: Bool {
        !query.isEmpty
            || severityRange != 1...10
            || fromDate != nil
            || toDate != nil
            || !selectedTags.isEmpty
            || sort != .newestFirst
    }

    func clear() {
        query = ""
        severityRange = 1...10
        fromDate = nil
        toDate = nil
        selectedTags.removeAll()
        sort = .newestFirst
    }

    /// Apply the current filters to a list of logs.
    func apply(to logs: [SymptomLog]) -> [SymptomLog] {
        var out = logs
        if !query.isEmpty {
            let q = query.lowercased()
            out = out.filter {
                $0.symptomName.lowercased().contains(q)
                    || $0.description.lowercased().contains(q)
                    || $0.notes.lowercased().contains(q)
            }
        }
        out = out.filter { severityRange.contains($0.severity) }
        if let from = fromDate {
            out = out.filter { $0.startAt >= from }
        }
        if let to = toDate {
            out = out.filter { $0.startAt <= to }
        }
        if !selectedTags.isEmpty {
            out = out.filter { !selectedTags.isDisjoint(with: $0.contextTags) }
        }
        switch sort {
        case .newestFirst:    out.sort { $0.startAt > $1.startAt }
        case .oldestFirst:    out.sort { $0.startAt < $1.startAt }
        case .severityHigh:   out.sort { $0.severity > $1.severity }
        case .severityLow:    out.sort { $0.severity < $1.severity }
        }
        return out
    }

    /// Active-filter chip labels (for the active-filter row).
    var activeChips: [(id: String, label: String, remove: () -> Void)] {
        var chips: [(String, String, () -> Void)] = []
        if !query.isEmpty {
            chips.append(("query", "“\(query)”", { [self] in query = "" }))
        }
        if severityRange != 1...10 {
            let lo = severityRange.lowerBound, hi = severityRange.upperBound
            chips.append(("sev", "Severity \(lo)–\(hi)", { [self] in severityRange = 1...10 }))
        }
        if let from = fromDate {
            let f = DateFormatter(); f.dateFormat = "d MMM"
            chips.append(("from", "From \(f.string(from: from))", { [self] in fromDate = nil }))
        }
        if let to = toDate {
            let f = DateFormatter(); f.dateFormat = "d MMM"
            chips.append(("to", "To \(f.string(from: to))", { [self] in toDate = nil }))
        }
        for tag in selectedTags.sorted() {
            chips.append(("tag-\(tag)", "Tag · \(tag)", { [self] in selectedTags.remove(tag) }))
        }
        return chips.map { (id: $0.0, label: $0.1, remove: $0.2) }
    }
}
