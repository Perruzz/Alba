import Foundation
import SwiftData

@Model
final class DailyActivityRecord {
    var id: UUID = UUID()
    var date: Date = Date()
    var steps: Int = 0
    var distanceMeters: Double = 0
    var sourceRaw: String = "manual"

    init(date: Date = Date(), steps: Int, distanceMeters: Double, source: String = "manual") {
        self.date = Calendar.current.startOfDay(for: date)
        self.steps = steps
        self.distanceMeters = distanceMeters
        self.sourceRaw = source
    }
}

@Model
final class MealEntry {
    var id: UUID = UUID()
    var date: Date = Date()
    var mealTypeRaw: String = MealType.pranzo.rawValue
    var title: String = ""
    var ingredientsSummary: String = ""
    var calories: Double = 0
    var carbsGrams: Double = 0
    var fatGrams: Double = 0
    var proteinGrams: Double = 0
    var fiberGrams: Double = 0
    var veggieServings: Double = 0
    var photoRelativePath: String?
    var feedbackLabel: String = ""
    var suggestedAlternatives: String = ""
    var recognizedByAI: Bool = false

    init(
        date: Date = Date(),
        mealType: MealType,
        title: String,
        ingredientsSummary: String,
        calories: Double,
        carbsGrams: Double,
        fatGrams: Double,
        proteinGrams: Double,
        fiberGrams: Double,
        veggieServings: Double,
        photoRelativePath: String? = nil,
        feedbackLabel: String = "",
        suggestedAlternatives: String = "",
        recognizedByAI: Bool = false
    ) {
        self.date = date
        self.mealTypeRaw = mealType.rawValue
        self.title = title
        self.ingredientsSummary = ingredientsSummary
        self.calories = calories
        self.carbsGrams = carbsGrams
        self.fatGrams = fatGrams
        self.proteinGrams = proteinGrams
        self.fiberGrams = fiberGrams
        self.veggieServings = veggieServings
        self.photoRelativePath = photoRelativePath
        self.feedbackLabel = feedbackLabel
        self.suggestedAlternatives = suggestedAlternatives
        self.recognizedByAI = recognizedByAI
    }

    var mealType: MealType {
        get { MealType(rawValue: mealTypeRaw) ?? .pranzo }
        set { mealTypeRaw = newValue.rawValue }
    }
}
