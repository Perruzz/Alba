import Foundation

struct FoodCatalogItem: Identifiable, Sendable, Hashable {
    let id: String
    let name: String
    let brandExample: String
    let servingLabel: String
    let calories: Double
    let carbsGrams: Double
    let fatGrams: Double
    let proteinGrams: Double
    let fiberGrams: Double
    let veggieServings: Double
}

struct MealEvaluationResult: Sendable, Equatable {
    let feedbackLabel: String
    let tone: String // "optimal", "warning", "alert"
    let detailMessage: String
    let suggestedAlternatives: [String]
}

enum FoodCatalog {
    static let items: [FoodCatalogItem] = [
        FoodCatalogItem(id: "fage_total", name: "Yogurt greco 2% (170g)", brandExample: "Fage Total 2%", servingLabel: "1 vasetto", calories: 124, carbsGrams: 6.5, fatGrams: 3.4, proteinGrams: 17.0, fiberGrams: 0, veggieServings: 0),
        FoodCatalogItem(id: "avena_alce_nero", name: "Fiocchi d'avena integrali (50g)", brandExample: "Alce Nero / Quaker", servingLabel: "50 g", calories: 186, carbsGrams: 30.0, fatGrams: 3.5, proteinGrams: 6.8, fiberGrams: 5.2, veggieServings: 0),
        FoodCatalogItem(id: "pane_pema", name: "Pane integrale di segale (2 fette)", brandExample: "Pema Segale Integrale", servingLabel: "100 g", calories: 195, carbsGrams: 36.0, fatGrams: 1.5, proteinGrams: 5.8, fiberGrams: 8.5, veggieServings: 0),
        FoodCatalogItem(id: "uova_naturelle", name: "Uova biologiche (2 uova)", brandExample: "Le Naturelle Bio", servingLabel: "2 medie", calories: 155, carbsGrams: 1.0, fatGrams: 11.0, proteinGrams: 13.0, fiberGrams: 0, veggieServings: 0),
        FoodCatalogItem(id: "salmone_rio_mare", name: "Salmone al naturale (100g)", brandExample: "Rio Mare Natura", servingLabel: "100 g", calories: 165, carbsGrams: 0, fatGrams: 8.2, proteinGrams: 22.0, fiberGrams: 0, veggieServings: 0),
        FoodCatalogItem(id: "pasta_legumi_barilla", name: "Pasta di lenticchie rosse (80g)", brandExample: "Barilla Legumi", servingLabel: "80 g cruda", calories: 274, carbsGrams: 40.0, fatGrams: 1.4, proteinGrams: 20.8, fiberGrams: 6.1, veggieServings: 0),
        FoodCatalogItem(id: "pasta_integrale_rummo", name: "Pasta integrale (80g)", brandExample: "Rummo Integrale", servingLabel: "80 g cruda", calories: 276, carbsGrams: 53.0, fatGrams: 2.0, proteinGrams: 11.2, fiberGrams: 6.4, veggieServings: 0),
        FoodCatalogItem(id: "riso_venere_scotti", name: "Riso Venere integrale (80g)", brandExample: "Riso Scotti Venere", servingLabel: "80 g crudo", calories: 288, carbsGrams: 58.0, fatGrams: 2.1, proteinGrams: 7.2, fiberGrams: 3.4, veggieServings: 0),
        FoodCatalogItem(id: "ceci_valfrutta", name: "Ceci al vapore (150g)", brandExample: "Valfrutta al Vapore", servingLabel: "150 g", calories: 168, carbsGrams: 22.0, fatGrams: 2.8, proteinGrams: 9.8, fiberGrams: 7.8, veggieServings: 0.5),
        FoodCatalogItem(id: "olio_evo_monini", name: "Olio Extra Vergine d'Oliva (1 cucchiaio)", brandExample: "Monini Bios", servingLabel: "10 g", calories: 90, carbsGrams: 0, fatGrams: 10.0, proteinGrams: 0, fiberGrams: 0, veggieServings: 0),
        FoodCatalogItem(id: "avocado", name: "Avocado maturo (1/2 frutto)", brandExample: "Avocado Hass", servingLabel: "75 g", calories: 120, carbsGrams: 6.0, fatGrams: 11.0, proteinGrams: 1.5, fiberGrams: 5.0, veggieServings: 0.5),
        FoodCatalogItem(id: "insalata_mista", name: "Insalata verde, rucola e pomodorini", brandExample: "Bonduelle / Almaverde Bio", servingLabel: "150 g", calories: 38, carbsGrams: 5.2, fatGrams: 0.4, proteinGrams: 2.2, fiberGrams: 3.2, veggieServings: 1.5),
        FoodCatalogItem(id: "verdure_grigliate", name: "Zucchine, melanzane e peperoni al forno", brandExample: "Verdure fresche di stagione", servingLabel: "200 g", calories: 64, carbsGrams: 10.5, fatGrams: 0.8, proteinGrams: 2.8, fiberGrams: 4.8, veggieServings: 2.0),
        FoodCatalogItem(id: "vellutata_zucca", name: "Vellutata di zucca e carote", brandExample: "DimmidiSì Fresca", servingLabel: "300 g", calories: 126, carbsGrams: 20.0, fatGrams: 3.2, proteinGrams: 3.6, fiberGrams: 5.4, veggieServings: 2.0),
        FoodCatalogItem(id: "petto_pollo", name: "Petto di pollo alle erbe (150g)", brandExample: "Fileni Bio", servingLabel: "150 g", calories: 172, carbsGrams: 0.5, fatGrams: 2.4, proteinGrams: 35.0, fiberGrams: 0, veggieServings: 0),
        FoodCatalogItem(id: "tofu_alce_nero", name: "Tofu al naturale piastrato (125g)", brandExample: "Alce Nero / Taifun", servingLabel: "125 g", calories: 168, carbsGrams: 2.2, fatGrams: 10.0, proteinGrams: 17.5, fiberGrams: 1.8, veggieServings: 0),
        FoodCatalogItem(id: "noci_ventura", name: "Noci sgusciate (25g)", brandExample: "Ventura BBExtra", servingLabel: "25 g", calories: 164, carbsGrams: 3.4, fatGrams: 16.0, proteinGrams: 3.8, fiberGrams: 1.7, veggieServings: 0),
        FoodCatalogItem(id: "mandorle_noberasco", name: "Mandorle naturali (25g)", brandExample: "Noberasco", servingLabel: "25 g", calories: 148, carbsGrams: 4.5, fatGrams: 12.6, proteinGrams: 5.2, fiberGrams: 3.0, veggieServings: 0),
        FoodCatalogItem(id: "frutti_bosco", name: "Mirtilli e lamponi freschi (125g)", brandExample: "Sant'Orsola", servingLabel: "125 g", calories: 64, carbsGrams: 13.0, fatGrams: 0.5, proteinGrams: 1.2, fiberGrams: 4.5, veggieServings: 0.5),
        FoodCatalogItem(id: "cioccolato_lindt85", name: "Cioccolato fondente 85% (20g)", brandExample: "Lindt Excellence 85%", servingLabel: "2 quadretti", calories: 116, carbsGrams: 4.4, fatGrams: 9.2, proteinGrams: 2.5, fiberGrams: 2.4, veggieServings: 0),
        FoodCatalogItem(id: "kefir_milk", name: "Kefir naturale bianco (200ml)", brandExample: "Milk / Mila Kefir", servingLabel: "200 ml", calories: 98, carbsGrams: 9.0, fatGrams: 3.2, proteinGrams: 7.4, fiberGrams: 0, veggieServings: 0),
        FoodCatalogItem(id: "bresaola_rigamonti", name: "Bresaola punta d'anca (70g)", brandExample: "Rigamonti", servingLabel: "70 g", calories: 106, carbsGrams: 0.3, fatGrams: 1.6, proteinGrams: 22.4, fiberGrams: 0, veggieServings: 0)
    ]

    static func evaluateMeal(
        calories: Double,
        carbs: Double,
        fat: Double,
        protein: Double,
        fiber: Double,
        veggies: Double,
        consumedCaloriesBeforeMeal: Double,
        targets: DailyNutritionTargets
    ) -> MealEvaluationResult {
        let projectedTotal = consumedCaloriesBeforeMeal + calories
        let overTarget = projectedTotal > targets.targetCalories * 1.12
        let lowFiber = fiber < 4.5
        let lowProtein = protein < 14 && calories > 280
        let lowVeggie = veggies < 0.8 && calories > 320

        var alternatives: [String] = []
        if lowFiber {
            alternatives.append("Aggiungi 1 cucchiaio di semi di chia Probios o una fetta di pane di segale Pema (+5–8 g fibre).")
        }
        if lowVeggie {
            alternatives.append("Affianca un contorno veloce di spinacino Bonduelle o finocchi con Olio EVO Monini Bios.")
        }
        if lowProtein {
            alternatives.append("Completa con Yogurt greco Fage Total, 1 uovo Le Naturelle o ceci al vapore Valfrutta.")
        }
        if overTarget {
            alternatives.append("Per il prossimo spuntino scegli una bevanda calda senza zuccheri (Tè verde Pukka) o frutta fresca.")
        }
        if alternatives.isEmpty {
            alternatives.append("Ottimo bilanciamento: puoi completare con 2 quadretti di Lindt 85% o frutti di bosco Sant'Orsola.")
        }

        if overTarget {
            return MealEvaluationResult(
                feedbackLabel: "Oltre il target calorico",
                tone: "alert",
                detailMessage: "Con questo pasto raggiungi \(Int(projectedTotal)) kcal rispetto al tuo target di \(Int(targets.targetCalories)) kcal. Compensa con leggerezza al pasto successivo.",
                suggestedAlternatives: alternatives
            )
        }
        if lowFiber || lowVeggie {
            return MealEvaluationResult(
                feedbackLabel: "Leggermente carente in fibre",
                tone: "warning",
                detailMessage: "L'energia del piatto è buona, ma fibre (\(Int(fiber)) g) e verdure possono salire per sostenere sazietà e glicemia.",
                suggestedAlternatives: alternatives
            )
        }
        if lowProtein {
            return MealEvaluationResult(
                feedbackLabel: "Proteine migliorabili",
                tone: "warning",
                detailMessage: "Il pasto è un po' sbilanciato verso carboidrati/grassi; una quota proteica maggiore stabilizza l'energia.",
                suggestedAlternatives: alternatives
            )
        }
        return MealEvaluationResult(
            feedbackLabel: "In equilibrio",
            tone: "optimal",
            detailMessage: "Pasto armonico per energia, proteine (\(Int(protein)) g), grassi buoni e fibre (\(Int(fiber)) g) rispetto al tuo fabbisogno.",
            suggestedAlternatives: alternatives
        )
    }
}
