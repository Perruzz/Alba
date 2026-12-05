import Foundation
import UIKit

struct MealAnalysisResult: Sendable, Equatable {
    let title: String
    let ingredientsSummary: String
    let calories: Double
    let carbsGrams: Double
    let fatGrams: Double
    let proteinGrams: Double
    let fiberGrams: Double
    let veggieServings: Double
    let confidenceNote: String
}

struct MoodReflectionResult: Sendable, Equatable {
    let empatheticReflection: String
    let practicalTip: String
}

protocol AIServiceProtocol: Sendable {
    func analyzeMealPhoto(_ image: UIImage, mealType: MealType) async -> MealAnalysisResult
    func extractLabValues(fromText rawText: String) async -> [ParsedLabMarker]
    func reflectOnMoodJournal(
        moodLevel: Int,
        moodTag: MoodTag,
        eventsText: String,
        thoughtsText: String,
        recentMoodAverage: Double
    ) async -> MoodReflectionResult
}

enum AIServiceFactory {
    static func current(provider: AIProviderType) -> any AIServiceProtocol {
        switch provider {
        case .local:
            return LocalMockAIService()
        case .gemini, .openai:
            if let key = KeychainService.readSecret(account: provider.rawValue), !key.isEmpty {
                return RemoteAIService(provider: provider, apiKey: key)
            }
            return LocalMockAIService()
        }
    }
}
