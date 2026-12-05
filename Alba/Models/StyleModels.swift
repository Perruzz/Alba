import Foundation
import SwiftData

@Model
final class OutfitEntry {
    var id: UUID = UUID()
    var date: Date = Date()
    var title: String = ""
    var moodRaw: String = OutfitMood.accogliente.rawValue
    var contextRaw: String = OutfitContext.ufficio.rawValue
    var seasonRaw: String = Season.autunno.rawValue
    var itemsSummary: String = ""
    var paletteHexesRaw: String = "#A68A73,#FAF7F2,#8FA98F"
    var photoRelativePath: String?
    var confidenceScore: Int = 4 // 1...5
    var notes: String = ""

    init(
        date: Date = Date(),
        title: String,
        mood: OutfitMood,
        context: OutfitContext,
        season: Season = .current,
        itemsSummary: String,
        paletteHexes: [String] = ["#A68A73", "#FAF7F2", "#8FA98F"],
        photoRelativePath: String? = nil,
        confidenceScore: Int = 4,
        notes: String = ""
    ) {
        self.date = date
        self.title = title
        self.moodRaw = mood.rawValue
        self.contextRaw = context.rawValue
        self.seasonRaw = season.rawValue
        self.itemsSummary = itemsSummary
        self.paletteHexesRaw = paletteHexes.joined(separator: ",")
        self.photoRelativePath = photoRelativePath
        self.confidenceScore = confidenceScore
        self.notes = notes
    }

    var mood: OutfitMood {
        get { OutfitMood(rawValue: moodRaw) ?? .accogliente }
        set { moodRaw = newValue.rawValue }
    }

    var context: OutfitContext {
        get { OutfitContext(rawValue: contextRaw) ?? .ufficio }
        set { contextRaw = newValue.rawValue }
    }

    var season: Season {
        get { Season(rawValue: seasonRaw) ?? .autunno }
        set { seasonRaw = newValue.rawValue }
    }

    var paletteHexes: [String] {
        paletteHexesRaw.split(separator: ",").map(String.init)
    }
}
