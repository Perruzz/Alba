import Foundation
import UIKit

struct LocalMockAIService: AIServiceProtocol {
    func analyzeMealPhoto(_ image: UIImage, mealType: MealType) async -> MealAnalysisResult {
        try? await Task.sleep(nanoseconds: 350_000_000)

        let warmthScore = dominantWarmthRatio(image)
        switch mealType {
        case .colazione:
            if warmthScore > 0.55 {
                return MealAnalysisResult(
                    title: "Porridge d'avena con frutti di bosco e mandorle",
                    ingredientsSummary: "Fiocchi d'avena Alce Nero, latte d'avena Oatly, mirtilli Sant'Orsola, mandorle Noberasco",
                    calories: 365,
                    carbsGrams: 46,
                    fatGrams: 12,
                    proteinGrams: 14,
                    fiberGrams: 8.5,
                    veggieServings: 0.5,
                    confidenceNote: "Analisi locale offline basata su composizione cromatica e fascia oraria."
                )
            } else {
                return MealAnalysisResult(
                    title: "Yogurt greco, pane di segale e avocado",
                    ingredientsSummary: "Fage Total 2%, pane Pema segale, 1/2 avocado, semi di chia Probios",
                    calories: 390,
                    carbsGrams: 34,
                    fatGrams: 15,
                    proteinGrams: 24,
                    fiberGrams: 9.0,
                    veggieServings: 0.5,
                    confidenceNote: "Analisi locale offline pronta per essere rifinita manualmente."
                )
            }
        case .pranzo:
            if warmthScore > 0.52 {
                return MealAnalysisResult(
                    title: "Bowl di riso Venere, salmone e verdure di stagione",
                    ingredientsSummary: "Riso Scotti Venere, salmone Rio Mare Natura, zucchine grigliate, Olio EVO Monini Bios",
                    calories: 560,
                    carbsGrams: 58,
                    fatGrams: 18,
                    proteinGrams: 33,
                    fiberGrams: 7.2,
                    veggieServings: 2.0,
                    confidenceNote: "Stima offline equilibrata su piatto unico mediterraneo."
                )
            } else {
                return MealAnalysisResult(
                    title: "Pasta di lenticchie con pomodorini e rucola",
                    ingredientsSummary: "Pasta di lenticchie Barilla Legumi, rucola Almaverde Bio, Olio EVO Monini, scaglie di grana",
                    calories: 485,
                    carbsGrams: 52,
                    fatGrams: 13,
                    proteinGrams: 27,
                    fiberGrams: 9.5,
                    veggieServings: 1.5,
                    confidenceNote: "Stima offline basata su piatto ricco di fibre e proteine."
                )
            }
        case .cena:
            return MealAnalysisResult(
                title: "Vellutata di zucca con ceci al vapore e olio EVO",
                ingredientsSummary: "Vellutata DimmidiSì, ceci Valfrutta, crostini di segale Pema, Olio EVO Monini Bios",
                calories: 410,
                carbsGrams: 44,
                fatGrams: 14,
                proteinGrams: 18,
                fiberGrams: 11.2,
                veggieServings: 2.5,
                confidenceNote: "Stima offline per pasto serale leggero e ricco di fibre."
            )
        case .spuntino:
            return MealAnalysisResult(
                title: "Kefir naturale con noci e cioccolato 85%",
                ingredientsSummary: "Kefir Mila, noci Ventura, cioccolato fondente Lindt Excellence 85%",
                calories: 245,
                carbsGrams: 15,
                fatGrams: 16,
                proteinGrams: 10,
                fiberGrams: 3.5,
                veggieServings: 0,
                confidenceNote: "Stima offline per spuntino saziante a basso carico glicemico."
            )
        }
    }

    func extractLabValues(fromText rawText: String) async -> [ParsedLabMarker] {
        LabReportParser.parse(rawText: rawText)
    }

    func reflectOnMoodJournal(
        moodLevel: Int,
        moodTag: MoodTag,
        eventsText: String,
        thoughtsText: String,
        recentMoodAverage: Double
    ) async -> MoodReflectionResult {
        let combined = (eventsText + " " + thoughtsText).lowercased()

        let mentionsWork = combined.contains("lavoro") || combined.contains("call") || combined.contains("scaden") || combined.contains("ufficio")
        let mentionsSleep = combined.contains("sonno") || combined.contains("dormit") || combined.contains("stanchezz") || combined.contains("stanco")
        let mentionsMovement = combined.contains("cammin") || combined.contains("cors") || combined.contains("yoga") || combined.contains("allen")

        let trendNote: String
        if Double(moodLevel) > recentMoodAverage + 0.4 {
            trendNote = "Oggi il tuo tono emotivo è in risalita rispetto alla media degli ultimi giorni (\(String(format: "%.1f", recentMoodAverage))/5)."
        } else if Double(moodLevel) < recentMoodAverage - 0.5 {
            trendNote = "Oggi senti un po' più di fatica rispetto agli ultimi giorni: accogli questo segnale senza pretendere il massimo ritmo."
        } else {
            trendNote = "Il tuo stato d'animo resta coerente con l'andamento recente (\(String(format: "%.1f", recentMoodAverage))/5)."
        }

        let reflection: String
        switch moodTag {
        case .ansioso, .sopraffatto:
            reflection = "\(trendNote) Quando i pensieri si affollano\(mentionsWork ? " attorno agli impegni lavorativi" : ""), il corpo tende a restare in allerta anche a giornata finita. Mettere per iscritto ciò che pesa è già un modo efficace per dargli un confine."
        case .stanco:
            reflection = "\(trendNote) La stanchezza che descrivi\(mentionsSleep ? " e il bisogno di riposo" : "") chiedono spazi più morbidi e meno stimoli serali, più che forza di volontà extra."
        case .sereno, .grato, .ispirato, .concentrato:
            reflection = "\(trendNote) Emerge una bella presenza mentale\(mentionsMovement ? ", sostenuta anche dal movimento che ti sei concesso" : ""). Annotare cosa ha nutrito questo stato ti aiuterà a ritrovarlo nelle giornate più dense."
        }

        let tip: String
        if moodLevel <= 2 || moodTag == .ansioso || moodTag == .sopraffatto {
            tip = "Scegli una sola priorità per domani mattina e concediti 3 minuti di 'Ancora' prima di dormire, lontano dagli schermi."
        } else if moodTag == .stanco {
            tip = "Prepara una bevanda calda senza caffeina (es. Pukka Night Time) e anticipa il riposo di 20 minuti stasera."
        } else {
            tip = "Fissa un piccolo gesto piacevole anche domani (una camminata di 10 minuti alla luce naturale o 4 minuti di lettura)."
        }

        return MoodReflectionResult(empatheticReflection: reflection, practicalTip: tip)
    }

    private func dominantWarmthRatio(_ image: UIImage) -> Double {
        guard let cgImage = image.cgImage else { return 0.5 }
        let width = 16
        let height = 16
        var rawData = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let ctx = CGContext(
            data: &rawData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return 0.5
        }
        ctx.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        var warmPixels = 0
        let total = width * height
        for idx in stride(from: 0, to: rawData.count, by: 4) {
            let r = Int(rawData[idx])
            let g = Int(rawData[idx + 1])
            let b = Int(rawData[idx + 2])
            if r >= g && r > b { warmPixels += 1 }
        }
        return Double(warmPixels) / Double(max(1, total))
    }
}
