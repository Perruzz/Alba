import Foundation
import UIKit

/// Client AI remoto opzionale (OpenAI / Google Gemini) attivabile con chiave salvata in Keychain.
/// In assenza di rete o in caso di errore HTTP, ricade in modo trasparente su `LocalMockAIService`.
struct RemoteAIService: AIServiceProtocol {
    let provider: AIProviderType
    let apiKey: String
    private let fallback = LocalMockAIService()

    func analyzeMealPhoto(_ image: UIImage, mealType: MealType) async -> MealAnalysisResult {
        guard let jpegData = image.jpegData(compressionQuality: 0.65) else {
            return await fallback.analyzeMealPhoto(image, mealType: mealType)
        }
        let base64 = jpegData.base64EncodedString()
        let prompt = """
        Analizza questo piatto (\(mealType.label)) e rispondi SOLO in JSON valido con le chiavi:
        title (string, italiano), ingredientsSummary (string), calories (number), carbsGrams (number), fatGrams (number), proteinGrams (number), fiberGrams (number), veggieServings (number).
        """
        if let jsonText = await sendPrompt(prompt, imageBase64: base64),
           let parsed = decodeMealJSON(jsonText) {
            return parsed
        }
        return await fallback.analyzeMealPhoto(image, mealType: mealType)
    }

    func extractLabValues(fromText rawText: String) async -> [ParsedLabMarker] {
        // Il parser strutturato locale gestisce istantaneamente i principali 36 biomarcatori.
        await fallback.extractLabValues(fromText: rawText)
    }

    func reflectOnMoodJournal(
        moodLevel: Int,
        moodTag: MoodTag,
        eventsText: String,
        thoughtsText: String,
        recentMoodAverage: Double
    ) async -> MoodReflectionResult {
        let prompt = """
        Sei un compagno di riflessione empatico e non clinico nell'app Alba.
        Stato d'animo oggi: \(moodLevel)/5 (\(moodTag.label)). Media recente: \(String(format: "%.1f", recentMoodAverage))/5.
        Avvenimenti: \(eventsText)
        Pensieri: \(thoughtsText)
        Rispondi SOLO in JSON con chiavi: empatheticReflection (max 3 frasi in italiano caldo) e practicalTip (1 consiglio pratico per oggi/domani).
        """
        if let jsonText = await sendPrompt(prompt, imageBase64: nil),
           let data = extractJSONObject(from: jsonText),
           let obj = try? JSONSerialization.jsonObject(with: data) as? [String: String],
           let reflection = obj["empatheticReflection"],
           let tip = obj["practicalTip"] {
            return MoodReflectionResult(empatheticReflection: reflection, practicalTip: tip)
        }
        return await fallback.reflectOnMoodJournal(
            moodLevel: moodLevel,
            moodTag: moodTag,
            eventsText: eventsText,
            thoughtsText: thoughtsText,
            recentMoodAverage: recentMoodAverage
        )
    }

    private func sendPrompt(_ prompt: String, imageBase64: String?) async -> String? {
        switch provider {
        case .local:
            return nil
        case .openai:
            return await callOpenAI(prompt: prompt, imageBase64: imageBase64)
        case .gemini:
            return await callGemini(prompt: prompt, imageBase64: imageBase64)
        }
    }

    private func callOpenAI(prompt: String, imageBase64: String?) async -> String? {
        guard let url = URL(string: "https://api.openai.com/v1/chat/completions") else { return nil }
        var contentParts: [[String: Any]] = [["type": "text", "text": prompt]]
        if let imageBase64 {
            contentParts.append([
                "type": "image_url",
                "image_url": ["url": "data:image/jpeg;base64,\(imageBase64)"]
            ])
        }
        let body: [String: Any] = [
            "model": "gpt-4o-mini",
            "messages": [["role": "user", "content": contentParts]],
            "temperature": 0.3
        ]
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 15
        req.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        guard let (data, response) = try? await URLSession.shared.data(for: req),
              let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = root["choices"] as? [[String: Any]],
              let message = choices.first?["message"] as? [String: Any],
              let text = message["content"] as? String else {
            return nil
        }
        return text
    }

    private func callGemini(prompt: String, imageBase64: String?) async -> String? {
        guard let url = URL(string: "https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=\(apiKey)") else {
            return nil
        }
        var parts: [[String: Any]] = [["text": prompt]]
        if let imageBase64 {
            parts.append(["inline_data": ["mime_type": "image/jpeg", "data": imageBase64]])
        }
        let body: [String: Any] = ["contents": [["parts": parts]]]
        var req = URLRequest(url: url)
        req.httpMethod = "POST"
        req.timeoutInterval = 15
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try? JSONSerialization.data(withJSONObject: body)

        guard let (data, response) = try? await URLSession.shared.data(for: req),
              let http = response as? HTTPURLResponse,
              (200...299).contains(http.statusCode),
              let root = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = root["candidates"] as? [[String: Any]],
              let content = candidates.first?["content"] as? [String: Any],
              let resParts = content["parts"] as? [[String: Any]],
              let text = resParts.first?["text"] as? String else {
            return nil
        }
        return text
    }

    private func decodeMealJSON(_ text: String) -> MealAnalysisResult? {
        guard let data = extractJSONObject(from: text),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let title = obj["title"] as? String else {
            return nil
        }
        return MealAnalysisResult(
            title: title,
            ingredientsSummary: (obj["ingredientsSummary"] as? String) ?? "",
            calories: (obj["calories"] as? Double) ?? 420,
            carbsGrams: (obj["carbsGrams"] as? Double) ?? 45,
            fatGrams: (obj["fatGrams"] as? Double) ?? 14,
            proteinGrams: (obj["proteinGrams"] as? Double) ?? 22,
            fiberGrams: (obj["fiberGrams"] as? Double) ?? 6,
            veggieServings: (obj["veggieServings"] as? Double) ?? 1,
            confidenceNote: "Analizzato con \(provider.label)"
        )
    }

    private func extractJSONObject(from text: String) -> Data? {
        guard let start = text.firstIndex(of: "{"),
              let end = text.lastIndex(of: "}") else { return nil }
        return String(text[start...end]).data(using: .utf8)
    }
}
