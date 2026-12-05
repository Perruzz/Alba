import Foundation

struct ParsedLabMarker: Identifiable, Sendable, Equatable {
    let id: UUID
    var markerKey: String
    var displayName: String
    var category: LabCategory
    var value: Double
    var unit: String
    var confidenceNote: String

    init(
        id: UUID = UUID(),
        markerKey: String,
        displayName: String,
        category: LabCategory,
        value: Double,
        unit: String,
        confidenceNote: String = "Estratto automaticamente"
    ) {
        self.id = id
        self.markerKey = markerKey
        self.displayName = displayName
        self.category = category
        self.value = value
        self.unit = unit
        self.confidenceNote = confidenceNote
    }
}

enum LabReportParser {
    /// Estrae valori ematochimici da testo grezzo (PDF o OCR Vision) supportando formati decimali italiani.
    static func parse(rawText: String) -> [ParsedLabMarker] {
        let lines = rawText
            .replacingOccurrences(of: "\r\n", with: "\n")
            .components(separatedBy: "\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }

        var results: [ParsedLabMarker] = []
        var seenKeys: Set<String> = []

        for line in lines {
            let lower = line.lowercased()
            // Ordina per lunghezza dell'alias trovato (es. "emoglobina glicata" prima di "emoglobina")
            let candidates: [(def: LabMarkerDefinition, alias: String)] = LabReferenceCatalog.allMarkers.compactMap { def in
                guard !seenKeys.contains(def.key) else { return nil }
                let matchingAliases = def.ocrAliases.filter { matchesAlias($0, in: lower) }
                guard let bestAlias = matchingAliases.max(by: { $0.count < $1.count }) else { return nil }
                return (def, bestAlias)
            }
            .sorted { $0.alias.count > $1.alias.count }

            if let match = candidates.first,
               let extracted = extractFirstNumber(after: match.alias, in: lower) {
                seenKeys.insert(match.def.key)
                results.append(
                    ParsedLabMarker(
                        markerKey: match.def.key,
                        displayName: match.def.displayName,
                        category: match.def.category,
                        value: extracted,
                        unit: match.def.unit
                    )
                )
            }
        }
        return results
    }

    private static func matchesAlias(_ alias: String, in text: String) -> Bool {
        let escaped = NSRegularExpression.escapedPattern(for: alias.lowercased())
        let pattern = "(?<![a-z0-9])\(escaped)(?![a-z0-9])"
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return text.contains(alias.lowercased())
        }
        let range = NSRange(text.startIndex..., in: text)
        return regex.firstMatch(in: text, range: range) != nil
    }

    private static func extractFirstNumber(after alias: String, in text: String) -> Double? {
        guard let aliasRange = text.range(of: alias.lowercased()) else { return nil }
        let suffix = String(text[aliasRange.upperBound...])
        let pattern = #"([0-9]+(?:[.,][0-9]+)?)"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
        let nsRange = NSRange(suffix.startIndex..., in: suffix)
        guard let match = regex.firstMatch(in: suffix, range: nsRange),
              let numRange = Range(match.range(at: 1), in: suffix) else {
            return nil
        }
        let normalized = suffix[numRange].replacingOccurrences(of: ",", with: ".")
        return Double(normalized)
    }
}
