import Foundation

struct RSSItemDTO: Sendable {
    let title: String
    let link: String?
    let summary: String
    let pubDate: Date?
}

enum RSSFeedService {
    static func fetchItems(from urlString: String) async throws -> [RSSItemDTO] {
        guard let url = URL(string: urlString),
              ["http", "https"].contains(url.scheme?.lowercased() ?? "") else {
            return []
        }

        var request = URLRequest(url: url)
        request.timeoutInterval = 8
        let (data, _) = try await URLSession.shared.data(for: request)
        let delegate = SimpleRSSXMLParser()
        let parser = XMLParser(data: data)
        parser.delegate = delegate
        parser.parse()
        return Array(delegate.items.prefix(8))
    }
}

private final class SimpleRSSXMLParser: NSObject, XMLParserDelegate {
    var items: [RSSItemDTO] = []

    private var currentElement = ""
    private var insideItem = false
    private var currentTitle = ""
    private var currentLink = ""
    private var currentSummary = ""
    private var currentDate = ""

    func parser(
        _ parser: XMLParser,
        didStartElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?,
        attributes attributeDict: [String: String] = [:]
    ) {
        currentElement = elementName.lowercased()
        if currentElement == "item" || currentElement == "entry" {
            insideItem = true
            currentTitle = ""
            currentLink = ""
            currentSummary = ""
            currentDate = ""
        } else if insideItem && currentElement == "link", let href = attributeDict["href"], currentLink.isEmpty {
            currentLink = href
        }
    }

    func parser(_ parser: XMLParser, foundCharacters string: String) {
        guard insideItem else { return }
        switch currentElement {
        case "title": currentTitle += string
        case "link": currentLink += string
        case "description", "summary", "content": currentSummary += string
        case "pubdate", "updated", "published": currentDate += string
        default: break
        }
    }

    func parser(
        _ parser: XMLParser,
        didEndElement elementName: String,
        namespaceURI: String?,
        qualifiedName qName: String?
    ) {
        let lower = elementName.lowercased()
        if lower == "item" || lower == "entry" {
            insideItem = false
            let cleanedTitle = stripHTML(currentTitle)
            let cleanedSummary = stripHTML(currentSummary)
            if !cleanedTitle.isEmpty {
                items.append(
                    RSSItemDTO(
                        title: cleanedTitle,
                        link: currentLink.trimmingCharacters(in: .whitespacesAndNewlines),
                        summary: cleanedSummary,
                        pubDate: parseRFC822(currentDate)
                    )
                )
            }
        }
    }

    private func stripHTML(_ raw: String) -> String {
        raw.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
            .replacingOccurrences(of: "&nbsp;", with: " ")
            .replacingOccurrences(of: "&amp;", with: "&")
            .replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func parseRFC822(_ raw: String) -> Date? {
        let trimmed = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        let f1 = DateFormatter()
        f1.locale = Locale(identifier: "en_US_POSIX")
        f1.dateFormat = "EEE, dd MMM yyyy HH:mm:ss Z"
        if let d = f1.date(from: trimmed) { return d }
        let iso = ISO8601DateFormatter()
        return iso.date(from: trimmed)
    }
}
