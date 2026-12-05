import PhotosUI
import SwiftData
import SwiftUI

struct AddMealSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Environment(WellnessProgressManager.self) private var progressManager

    @Query private var profiles: [UserProfile]

    let consumedCaloriesToday: Double
    let targets: DailyNutritionTargets

    @State private var mealType: MealType = .pranzo
    @State private var title = ""
    @State private var ingredientsSummary = ""
    @State private var calories: Double = 420
    @State private var carbsGrams: Double = 46
    @State private var fatGrams: Double = 14
    @State private var proteinGrams: Double = 24
    @State private var fiberGrams: Double = 7
    @State private var veggieServings: Double = 1.5

    @State private var selectedPhotoItem: PhotosPickerItem?
    @State private var capturedImage: UIImage?
    @State private var isAnalyzing = false
    @State private var aiNote = ""
    @State private var selectedCatalogIds: Set<String> = []

    private var profile: UserProfile { profiles.first ?? UserProfile() }

    private var liveEvaluation: MealEvaluationResult {
        FoodCatalog.evaluateMeal(
            calories: calories,
            carbs: carbsGrams,
            fat: fatGrams,
            protein: proteinGrams,
            fiber: fiberGrams,
            veggies: veggieServings,
            consumedCaloriesBeforeMeal: consumedCaloriesToday,
            targets: targets
        )
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Momento della giornata") {
                    Picker("Pasto", selection: $mealType) {
                        ForEach(MealType.allCases) { type in
                            Text(type.label).tag(type)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Riconoscimento piatto tramite foto AI") {
                    PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                        Label("Scegli o scatta foto del piatto", systemImage: "camera.fill")
                    }
                    Button {
                        simulatePhotoAnalysis()
                    } label: {
                        Label("Prova stima AI con piatto di esempio", systemImage: "sparkles")
                    }

                    if isAnalyzing {
                        HStack(spacing: 10) {
                            ProgressView()
                            Text("Analisi nutrizionale del piatto...")
                                .font(AlbaTypography.caption)
                        }
                    }
                    if let capturedImage {
                        Image(uiImage: capturedImage)
                            .resizable()
                            .scaledToFill()
                            .frame(height: 140)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    if !aiNote.isEmpty {
                        Text(aiNote)
                            .font(AlbaTypography.micro)
                            .foregroundStyle(AlbaTheme.accentPrimaryDeep)
                    }
                }

                Section("Componi rapidamente da alimenti & marche") {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(FoodCatalog.items) { item in
                                let picked = selectedCatalogIds.contains(item.id)
                                Button {
                                    toggleCatalogItem(item)
                                } label: {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.brandExample)
                                            .font(AlbaTypography.micro.weight(.semibold))
                                        Text(item.name)
                                            .font(AlbaTypography.micro)
                                            .lineLimit(1)
                                    }
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 7)
                                    .foregroundStyle(picked ? Color.white : AlbaTheme.textPrimary)
                                    .background(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .fill(picked ? AlbaTheme.accentPrimaryDeep : AlbaTheme.surfaceSecondary)
                                    )
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                }

                Section("Dettagli & Valori Nutrizionali") {
                    TextField("Nome del piatto", text: $title)
                    TextField("Ingredienti / marche", text: $ingredientsSummary)
                    Stepper("Calorie: \(Int(calories)) kcal", value: $calories, in: 30...2200, step: 20)
                    Stepper("Carboidrati: \(Int(carbsGrams)) g", value: $carbsGrams, in: 0...250, step: 2)
                    Stepper("Proteine: \(Int(proteinGrams)) g", value: $proteinGrams, in: 0...150, step: 2)
                    Stepper("Grassi: \(Int(fatGrams)) g", value: $fatGrams, in: 0...120, step: 1)
                    Stepper("Fibre: \(String(format: "%.1f", fiberGrams)) g", value: $fiberGrams, in: 0...45, step: 0.5)
                    Stepper("Porzioni verdure: \(String(format: "%.1f", veggieServings))", value: $veggieServings, in: 0...6, step: 0.5)
                }

                Section("Feedback immediato vs Fabbisogno") {
                    VStack(alignment: .leading, spacing: 8) {
                        AlbaStatusBadge(
                            text: liveEvaluation.feedbackLabel,
                            tone: liveEvaluation.tone == "optimal" ? .optimal : (liveEvaluation.tone == "alert" ? .alert : .warning)
                        )
                        Text(liveEvaluation.detailMessage)
                            .font(AlbaTypography.caption)
                            .foregroundStyle(AlbaTheme.textPrimary)
                        ForEach(liveEvaluation.suggestedAlternatives, id: \.self) { alt in
                            Text("• \(alt)")
                                .font(AlbaTypography.micro)
                                .foregroundStyle(AlbaTheme.textSecondary)
                        }
                    }
                }
            }
            .navigationTitle("Aggiungi Piatto")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Annulla") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Salva") {
                        saveMeal()
                        dismiss()
                    }
                    .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
                }
            }
            .onChange(of: selectedPhotoItem) { _, item in
                guard let item else { return }
                analyzeSelectedPhoto(item)
            }
        }
    }

    private func toggleCatalogItem(_ item: FoodCatalogItem) {
        if selectedCatalogIds.contains(item.id) {
            selectedCatalogIds.remove(item.id)
        } else {
            selectedCatalogIds.insert(item.id)
        }
        let chosen = FoodCatalog.items.filter { selectedCatalogIds.contains($0.id) }
        guard !chosen.isEmpty else { return }
        title = chosen.map(\.name).joined(separator: " + ")
        ingredientsSummary = chosen.map(\.brandExample).joined(separator: ", ")
        calories = chosen.reduce(0) { $0 + $1.calories }
        carbsGrams = chosen.reduce(0) { $0 + $1.carbsGrams }
        fatGrams = chosen.reduce(0) { $0 + $1.fatGrams }
        proteinGrams = chosen.reduce(0) { $0 + $1.proteinGrams }
        fiberGrams = chosen.reduce(0) { $0 + $1.fiberGrams }
        veggieServings = chosen.reduce(0) { $0 + $1.veggieServings }
    }

    private func analyzeSelectedPhoto(_ item: PhotosPickerItem) {
        isAnalyzing = true
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let img = UIImage(data: data) {
                let service = AIServiceFactory.current(provider: profile.aiProvider)
                let analysis = await service.analyzeMealPhoto(img, mealType: mealType)
                await MainActor.run {
                    capturedImage = img
                    apply(analysis)
                    isAnalyzing = false
                }
            } else {
                await MainActor.run { isAnalyzing = false }
            }
        }
    }

    private func simulatePhotoAnalysis() {
        isAnalyzing = true
        Task {
            let renderer = UIGraphicsImageRenderer(size: CGSize(width: 80, height: 80))
            let img = renderer.image { ctx in
                UIColor(red: 0.78, green: 0.54, blue: 0.44, alpha: 1).setFill()
                ctx.fill(CGRect(x: 0, y: 0, width: 80, height: 80))
            }
            let analysis = await LocalMockAIService().analyzeMealPhoto(img, mealType: mealType)
            await MainActor.run {
                apply(analysis)
                isAnalyzing = false
            }
        }
    }

    private func apply(_ analysis: MealAnalysisResult) {
        title = analysis.title
        ingredientsSummary = analysis.ingredientsSummary
        calories = analysis.calories
        carbsGrams = analysis.carbsGrams
        fatGrams = analysis.fatGrams
        proteinGrams = analysis.proteinGrams
        fiberGrams = analysis.fiberGrams
        veggieServings = analysis.veggieServings
        aiNote = analysis.confidenceNote
    }

    private func saveMeal() {
        var relPath: String? = nil
        if let capturedImage {
            relPath = try? SecureFileStore.saveJPEG(capturedImage, subfolder: .mealPhotos, prefix: "meal")
        }
        let eval = liveEvaluation
        let meal = MealEntry(
            mealType: mealType,
            title: title,
            ingredientsSummary: ingredientsSummary,
            calories: calories,
            carbsGrams: carbsGrams,
            fatGrams: fatGrams,
            proteinGrams: proteinGrams,
            fiberGrams: fiberGrams,
            veggieServings: veggieServings,
            photoRelativePath: relPath,
            feedbackLabel: eval.feedbackLabel,
            suggestedAlternatives: eval.suggestedAlternatives.joined(separator: " "),
            recognizedByAI: !aiNote.isEmpty
        )
        modelContext.insert(meal)
        progressManager.awardSap(action: .mealLogged, note: "\(mealType.label) registrata", in: modelContext)
    }
}
