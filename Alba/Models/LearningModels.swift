import Foundation
import SwiftData

@Model
final class CulturalArticle {
    var id: UUID = UUID()
    var slug: String = ""
    var title: String = ""
    var subtitle: String = ""
    var categoryRaw: String = ArticleCategory.culturaGenerale.rawValue
    var readingMinutes: Int = 4
    var sourceName: String = "Redazione Alba"
    var sourceURL: String?
    var publishedAt: Date = Date()
    var bodyParagraphsRaw: String = ""
    var keyTakeaway: String = ""
    var isBookmarked: Bool = false
    var isRead: Bool = false
    var isFromRSS: Bool = false

    init(
        slug: String,
        title: String,
        subtitle: String,
        category: ArticleCategory,
        readingMinutes: Int,
        sourceName: String = "Redazione Alba",
        sourceURL: String? = nil,
        publishedAt: Date = Date(),
        bodyParagraphs: [String],
        keyTakeaway: String,
        isBookmarked: Bool = false,
        isRead: Bool = false,
        isFromRSS: Bool = false
    ) {
        self.slug = slug
        self.title = title
        self.subtitle = subtitle
        self.categoryRaw = category.rawValue
        self.readingMinutes = readingMinutes
        self.sourceName = sourceName
        self.sourceURL = sourceURL
        self.publishedAt = publishedAt
        self.bodyParagraphsRaw = bodyParagraphs.joined(separator: "\n\n---\n\n")
        self.keyTakeaway = keyTakeaway
        self.isBookmarked = isBookmarked
        self.isRead = isRead
        self.isFromRSS = isFromRSS
    }

    var category: ArticleCategory {
        get { ArticleCategory(rawValue: categoryRaw) ?? .culturaGenerale }
        set { categoryRaw = newValue.rawValue }
    }

    var paragraphs: [String] {
        bodyParagraphsRaw
            .components(separatedBy: "\n\n---\n\n")
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }
}

@Model
final class RSSFeedSource {
    var id: UUID = UUID()
    var name: String = ""
    var urlString: String = ""
    var categoryRaw: String = ArticleCategory.attualita.rawValue
    var isEnabled: Bool = true
    var lastFetchedAt: Date?

    init(name: String, urlString: String, category: ArticleCategory, isEnabled: Bool = true) {
        self.name = name
        self.urlString = urlString
        self.categoryRaw = category.rawValue
        self.isEnabled = isEnabled
    }

    var category: ArticleCategory {
        get { ArticleCategory(rawValue: categoryRaw) ?? .attualita }
        set { categoryRaw = newValue.rawValue }
    }
}
