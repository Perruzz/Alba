import PhotosUI
import SwiftData
import SwiftUI

struct StyleOutfitView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query(sort: \OutfitEntry.date, order: .reverse) private var outfits: [OutfitEntry]

    @State private var selectedMood: OutfitMood = .accogliente
    @State private var selectedContext: OutfitContext = .ufficio
    @State private var selectedSeason: Season = .current
    @State private var showAddOutfit = false

    private var matchingSuggestions: [StyleSuggestion] {
        StyleCatalog.match(mood: selectedMood, context: selectedContext, season: selectedSeason)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                selectorCard
                suggestionsSection
                diarySection
            }
            .padding(.horizontal, 18)
            .padding(.top, 10)
            .padding(.bottom, AlbaSpacing.tabBarBottomClearance)
        }
        .albaPageBackground()
        .navigationTitle("Stile & Outfit")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddOutfit = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                }
            }
        }
        .sheet(isPresented: $showAddOutfit) {
            AddOutfitSheet(defaultMood: selectedMood, defaultContext: selectedContext, defaultSeason: selectedSeason)
        }
    }

    private var selectorCard: some View {
        AlbaCard {
            VStack(alignment: .leading, spacing: 12) {
                Text("Abbinamenti per il tuo stato d'animo")
                    .font(AlbaTypography.cardTitle)
                    .foregroundStyle(AlbaTheme.textPrimary)

                Picker("Mood", selection: $selectedMood) {
                    ForEach(OutfitMood.allCases) { m in
                        Text(m.label).tag(m)
                    }
                }
                .pickerStyle(.menu)

                Picker("Contesto", selection: $selectedContext) {
                    ForEach(OutfitContext.allCases) { c in
                        Text(c.label).tag(c)
                    }
                }
                .pickerStyle(.menu)

                AlbaSegmentedControl(options: Season.allCases, selection: $selectedSeason) { $0.label }
            }
        }
    }

    private var suggestionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            AlbaSectionHeader(title: "Ispirazioni di stile", subtitle: "Comfort, postura e immagine di sé")
            ForEach(matchingSuggestions.prefix(3)) { sug in
                AlbaCard {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack {
                            Text(sug.title)
                                .font(AlbaTypography.cardTitle)
                                .foregroundStyle(AlbaTheme.textPrimary)
                            Spacer()
                            HStack(spacing: 4) {
                                ForEach(sug.paletteHexes, id: \.self) { hex in
                                    Circle()
                                        .fill(Color(hex: hex))
                                        .frame(width: 16, height: 16)
                                        .overlay(Circle().strokeBorder(AlbaTheme.divider, lineWidth: 1))
                                }
                            }
                        }

                        ForEach(sug.pieces, id: \.self) { piece in
                            Text("• \(piece)")
                                .font(AlbaTypography.caption)
                                .foregroundStyle(AlbaTheme.textPrimary)
                        }

                        Text("Brand / stile di riferimento: " + sug.brandExamples.joined(separator: " · "))
                            .font(AlbaTypography.micro.weight(.semibold))
                            .foregroundStyle(AlbaTheme.accentSecondary)

                        Text(sug.psychologicalNote)
                            .font(AlbaTypography.quote)
                            .foregroundStyle(AlbaTheme.textSecondary)
                    }
                }
            }
        }
    }

    private var diarySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            AlbaSectionHeader(title: "Diario degli Outfit", subtitle: "\(outfits.count) look salvati")
            AlbaPrimaryButton(title: "Registra il tuo look di oggi", icon: "camera.fill") {
                showAddOutfit = true
            }

            if outfits.isEmpty {
                AlbaEmptyStateView(
                    icon: "tshirt",
                    title: "Nessun outfit registrato",
                    message: "Annota come ti senti nei tuoi capi preferiti per riconoscere cosa ti dà più agio e sicurezza."
                )
            } else {
                ForEach(outfits) { entry in
                    AlbaCard {
                        HStack(alignment: .top, spacing: 12) {
                            if let img = SecureFileStore.loadImage(forRelativePath: entry.photoRelativePath) {
                                Image(uiImage: img)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 68, height: 84)
                                    .clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            VStack(alignment: .leading, spacing: 5) {
                                HStack {
                                    Text(entry.title)
                                        .font(AlbaTypography.cardTitle)
                                        .foregroundStyle(AlbaTheme.textPrimary)
                                    Spacer()
                                    AlbaStatusBadge(text: entry.mood.label, tone: .optimal)
                                }
                                Text("\(entry.date.italianShortDate) · \(entry.context.label) · Agio \(entry.confidenceScore)/5")
                                    .font(AlbaTypography.micro)
                                    .foregroundStyle(AlbaTheme.textSecondary)
                                Text(entry.itemsSummary)
                                    .font(AlbaTypography.caption)
                                    .foregroundStyle(AlbaTheme.textPrimary)
                                if !entry.notes.isEmpty {
                                    Text(entry.notes)
                                        .font(AlbaTypography.micro)
                                        .foregroundStyle(AlbaTheme.textSecondary)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

private struct AddOutfitSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @State private var title = ""
    @State private var mood: OutfitMood
    @State private var context: OutfitContext
    @State private var season: Season
    @State private var itemsSummary = ""
    @State private var confidenceScore = 4
    @State private var notes = ""
    @State private var photoItem: PhotosPickerItem?
    @State private var selectedImage: UIImage?

    init(defaultMood: OutfitMood, defaultContext: OutfitContext, defaultSeason: Season) {
        _mood = State(initialValue: defaultMood)
        _context = State(initialValue: defaultContext)
        _season = State(initialValue: defaultSeason)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Il tuo look") {
                    TextField("Titolo (es. Maglione crema & blazer cacao)", text: $title)
                    TextField("Capi e brand (es. Uniqlo Merino, Veja)", text: $itemsSummary)
                    Picker("Mood", selection: $mood) {
                        ForEach(OutfitMood.allCases) { m in Text(m.label).tag(m) }
                    }
                    Picker("Contesto", selection: $context) {
                        ForEach(OutfitContext.allCases) { c in Text(c.label).tag(c) }
                    }
                    Stepper("Quanto ti sei sentito a tuo agio? \(confidenceScore)/5", value: $confidenceScore, in: 1...5)
                    TextField("Note", text: $notes)
                }

                Section("Foto outfit (opzionale)") {
                    PhotosPicker(selection: $photoItem, matching: .images) {
                        Label("Scegli foto look", systemImage: "photo")
                    }
                    if let selectedImage {
                        Image(uiImage: selectedImage)
                            .resizable()
                            .scaledToFit()
                            .frame(maxHeight: 150)
                    }
                }
            }
            .navigationTitle("Nuovo Outfit")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        var relPath: String? = nil
                        if let selectedImage {
                            relPath = try? SecureFileStore.saveJPEG(selectedImage, subfolder: .outfitPhotos, prefix: "outfit")
                        }
                        let entry = OutfitEntry(
                            title: title,
                            mood: mood,
                            context: context,
                            season: season,
                            itemsSummary: itemsSummary,
                            photoRelativePath: relPath,
                            confidenceScore: confidenceScore,
                            notes: notes
                        )
                        modelContext.insert(entry)
                        progressManager.awardSap(action: .outfitLogged, note: "Look registrato", in: modelContext)
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onChange(of: photoItem) { _, item in
                guard let item else { return }
                Task {
                    if let data = try? await item.loadTransferable(type: Data.self),
                       let img = UIImage(data: data) {
                        await MainActor.run { selectedImage = img }
                    }
                }
            }
        }
    }
}
