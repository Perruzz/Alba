import SwiftData
import SwiftUI

struct LearningView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query(sort: \CulturalArticle.publishedAt, order: .reverse) private var articles: [CulturalArticle]
    @Query private var feeds: [RSSFeedSource]

    @State private var selectedCategory: ArticleCategory? = nil
    @State private var onlyBookmarks = false
    @State private var readingArticle: CulturalArticle? = nil
    @State private var showRSSManager = false
    @State private var isRefreshingRSS = false
    @State private var rssMessage = ""

    private var filteredArticles: [CulturalArticle] {
        articles.filter { article in
            let catMatch = selectedCategory == nil || article.category == selectedCategory
            let bmMatch = !onlyBookmarks || article.isBookmarked
            return catMatch && bmMatch
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Toggle("Solo preferiti", isOn: $onlyBookmarks)
                        .font(AlbaTypography.caption.weight(.medium))
                        .tint(AlbaTheme.accentPrimaryDeep)
                    Spacer()
                    Button {
                        showRSSManager = true
                    } label: {
                        Label("Feed RSS", systemImage: "dot.radiowaves.up.forward")
                            .font(AlbaTypography.caption.weight(.semibold))
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }
                }

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        catPill("Tutte", selected: selectedCategory == nil) { selectedCategory = nil }
                        ForEach(ArticleCategory.allCases) { cat in
                            catPill(cat.label, selected: selectedCategory == cat) { selectedCategory = cat }
                        }
                    }
                }

                if !rssMessage.isEmpty {
                    Text(rssMessage)
                        .font(AlbaTypography.micro)
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }

                ForEach(filteredArticles) { article in
                    Button {
                        readingArticle = article
                    } label: {
                        AlbaCard {
                            VStack(alignment: .leading, spacing: 8) {
                                HStack {
                                    AlbaStatusBadge(text: article.category.label, tone: .neutral)
                                    Text("· \(article.readingMinutes) min")
                                        .font(AlbaTypography.micro)
                                        .foregroundStyle(AlbaTheme.textSecondary)
                                    Spacer()
                                    if article.isRead {
                                        Image(systemName: "checkmark.circle.fill")
                                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                                    }
                                    Button {
                                        article.isBookmarked.toggle()
                                        try? modelContext.save()
                                        HapticService.shared.selection()
                                    } label: {
                                        Image(systemName: article.isBookmarked ? "bookmark.fill" : "bookmark")
                                            .foregroundStyle(AlbaTheme.accentWarm)
                                    }
                                    .buttonStyle(.plain)
                                }
                                Text(article.title)
                                    .font(AlbaTypography.cardTitle)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                    .multilineTextAlignment(.leading)
                                Text(article.subtitle)
                                    .font(AlbaTypography.caption)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                                    .multilineTextAlignment(.leading)
                                Text(article.sourceName)
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.accentSecondary)
                            }
                        }
                    }
                    .buttonStyle(AlbaPressableButtonStyle())
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Cultura & Letture")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            DemoDataSeeder.seedCulturalArticlesIfNeeded(in: modelContext)
        }
        .sheet(item: $readingArticle) { article in
            ArticleReaderSheet(article: article) {
                if !article.isRead {
                    article.isRead = true
                    progressManager.awardSap(action: .articleRead, note: "Lettura completata", in: modelContext)
                }
            }
        }
        .sheet(isPresented: $showRSSManager) {
            RSSManagerSheet(feeds: feeds, isRefreshing: $isRefreshingRSS) { msg in
                rssMessage = msg
            }
        }
    }

    private func catPill(_ title: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button {
            HapticService.shared.selection()
            action()
        } label: {
            Text(title)
                .font(AlbaTypography.caption.weight(selected ? .semibold : .medium))
                .foregroundStyle(selected ? Color.white : AlbaTheme.textPrimary)
                .padding(.horizontal, 13)
                .padding(.vertical, 7)
                .background(Capsule().fill(selected ? AlbaTheme.accentPrimaryDeep : AlbaTheme.surfaceElevated))
                .overlay(Capsule().strokeBorder(AlbaTheme.divider, lineWidth: selected ? 0 : 1))
        }
        .buttonStyle(.plain)
    }
}

private struct ArticleReaderSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Bindable var article: CulturalArticle
    let onMarkRead: () -> Void

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    AlbaStatusBadge(text: "\(article.category.label) · \(article.readingMinutes) min", tone: .optimal)
                    Text(article.title)
                        .font(AlbaTypography.title)
                        .foregroundStyle(AlbaTheme.textPrimary)
                    Text(article.subtitle)
                        .font(AlbaTypography.quote)
                        .foregroundStyle(AlbaTheme.textSecondary)
                    Divider()

                    ForEach(article.paragraphs, id: \.self) { para in
                        Text(para)
                            .font(AlbaTypography.body)
                            .foregroundStyle(AlbaTheme.textPrimary)
                            .lineSpacing(5)
                    }

                    AlbaCard(background: AlbaTheme.surfaceSecondary.opacity(0.7)) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Idea da portare con te")
                                .font(AlbaTypography.caption.weight(.semibold))
                                .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                            Text(article.keyTakeaway)
                                .font(AlbaTypography.quote)
                                .foregroundStyle(AlbaTheme.textPrimary)
                        }
                    }

                    if let urlStr = article.sourceURL, let url = URL(string: urlStr) {
                        Link("Apri articolo originale", destination: url)
                            .font(AlbaTypography.caption.weight(.semibold))
                    }

                    AlbaPrimaryButton(
                        title: article.isRead ? "Già letta" : "Segna come letta (+10 linfa)",
                        icon: "checkmark.circle.fill"
                    ) {
                        onMarkRead()
                        dismiss()
                    }
                }
                .padding(20)
            }
            .albaPageBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Chiudi") { dismiss() } }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        article.isBookmarked.toggle()
                        try? modelContext.save()
                    } label: {
                        Image(systemName: article.isBookmarked ? "bookmark.fill" : "bookmark")
                            .foregroundStyle(AlbaTheme.accentWarm)
                    }
                }
            }
        }
    }
}

private struct RSSManagerSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext

    let feeds: [RSSFeedSource]
    @Binding var isRefreshing: Bool
    let onMessage: (String) -> Void

    @State private var name = ""
    @State private var urlString = ""
    @State private var category: ArticleCategory = .attualita

    var body: some View {
        NavigationStack {
            Form {
                Section("Aggiungi feed RSS") {
                    TextField("Nome fonte (es. Il Post / ANSA Cultura)", text: $name)
                    TextField("URL RSS (https://...)", text: $urlString)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                    Picker("Categoria", selection: $category) {
                        ForEach(ArticleCategory.allCases) { c in
                            Text(c.label).tag(c)
                        }
                    }
                    Button("Aggiungi sorgente") {
                        let feed = RSSFeedSource(name: name, urlString: urlString, category: category)
                        modelContext.insert(feed)
                        try? modelContext.save()
                        name = ""
                        urlString = ""
                    }
                    .disabled(name.isEmpty || urlString.isEmpty)
                }

                Section("Fonti configurate") {
                    if feeds.isEmpty {
                        Text("Nessun feed RSS personale configurato. Le pillole editoriali integrate sono sempre disponibili offline.")
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    } else {
                        ForEach(feeds) { f in
                            VStack(alignment: .leading) {
                                Text(f.name).font(AlbaTypography.bodyMedium)
                                Text(f.urlString).font(AlbaTypography.micro).foregroundStyle(AlbaTheme.textSecondary)
                            }
                        }
                        .onDelete { offsets in
                            for idx in offsets { modelContext.delete(feeds[idx]) }
                            try? modelContext.save()
                        }
                    }
                }

                if !feeds.isEmpty {
                    Section {
                        Button(isRefreshing ? "Aggiornamento..." : "Aggiorna articoli dai feed") {
                            refreshAll()
                        }
                        .disabled(isRefreshing)
                    }
                }
            }
            .navigationTitle("Feed RSS")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Fine") { dismiss() } }
            }
        }
    }

    private func refreshAll() {
        isRefreshing = true
        Task {
            var imported = 0
            for feed in feeds where feed.isEnabled {
                if let items = try? await RSSFeedService.fetchItems(from: feed.urlString) {
                    for dto in items {
                        let slug = "rss_\(dto.title.hashValue)"
                        let article = CulturalArticle(
                            slug: slug,
                            title: dto.title,
                            subtitle: dto.summary.isEmpty ? feed.name : String(dto.summary.prefix(140)),
                            category: feed.category,
                            readingMinutes: 3,
                            sourceName: feed.name,
                            sourceURL: dto.link,
                            publishedAt: dto.pubDate ?? Date(),
                            bodyParagraphs: [dto.summary.isEmpty ? dto.title : dto.summary],
                            keyTakeaway: "Articolo importato dal tuo feed \(feed.name).",
                            isFromRSS: true
                        )
                        modelContext.insert(article)
                        imported += 1
                    }
                }
            }
            try? modelContext.save()
            await MainActor.run {
                isRefreshing = false
                onMessage("Aggiornamento completato: \(imported) articoli importati.")
                dismiss()
            }
        }
    }
}
