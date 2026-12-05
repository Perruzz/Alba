import Foundation
import SwiftData

@Model
final class SleepRecord {
    var id: UUID = UUID()
    var date: Date = Date() // giorno del risveglio
    var bedTime: Date = Date()
    var wakeTime: Date = Date()
    var totalMinutes: Int = 450
    var remMinutes: Int = 95
    var deepMinutes: Int = 85
    var lightMinutes: Int = 245
    var awakeMinutes: Int = 25
    var perceivedQuality: Int = 4 // 1...5
    var morningEnergy: Int = 4 // 1...5
    var sourceRaw: String = "manual"
    var notes: String = ""

    init(
        date: Date = Date(),
        bedTime: Date,
        wakeTime: Date,
        totalMinutes: Int,
        remMinutes: Int,
        deepMinutes: Int,
        lightMinutes: Int,
        awakeMinutes: Int,
        perceivedQuality: Int,
        morningEnergy: Int,
        source: String = "manual",
        notes: String = ""
    ) {
        self.date = Calendar.current.startOfDay(for: date)
        self.bedTime = bedTime
        self.wakeTime = wakeTime
        self.totalMinutes = totalMinutes
        self.remMinutes = remMinutes
        self.deepMinutes = deepMinutes
        self.lightMinutes = lightMinutes
        self.awakeMinutes = awakeMinutes
        self.perceivedQuality = perceivedQuality
        self.morningEnergy = morningEnergy
        self.sourceRaw = source
        self.notes = notes
    }

    var totalHours: Double {
        Double(totalMinutes) / 60.0
    }

    var remPercentage: Double {
        guard totalMinutes > 0 else { return 0 }
        return (Double(remMinutes) / Double(totalMinutes)) * 100.0
    }

    var deepPercentage: Double {
        guard totalMinutes > 0 else { return 0 }
        return (Double(deepMinutes) / Double(totalMinutes)) * 100.0
    }

    var sleepScore: Int {
        let durationScore = min(45.0, (totalHours / 7.8) * 45.0)
        let remRatio = remPercentage
        let remScore = remRatio >= 18 && remRatio <= 27 ? 25.0 : max(8.0, 25.0 - abs(remRatio - 22.0) * 1.4)
        let qualityScore = (Double(perceivedQuality) / 5.0) * 30.0
        return Int(min(100, max(20, (durationScore + remScore + qualityScore).rounded())))
    }
}
