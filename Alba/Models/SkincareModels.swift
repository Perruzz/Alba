import Foundation
import SwiftData

@Model
final class SkincareCompletionLog {
    var id: UUID = UUID()
    var date: Date = Date()
    var periodRaw: String = SkincarePeriod.mattina.rawValue
    var completedStepIdsRaw: String = ""
    var totalSteps: Int = 0
    var skinFeelingNote: String = ""

    init(
        date: Date = Date(),
        period: SkincarePeriod,
        completedStepIds: [String],
        totalSteps: Int,
        skinFeelingNote: String = ""
    ) {
        self.date = Calendar.current.startOfDay(for: date)
        self.periodRaw = period.rawValue
        self.completedStepIdsRaw = completedStepIds.joined(separator: ",")
        self.totalSteps = totalSteps
        self.skinFeelingNote = skinFeelingNote
    }

    var period: SkincarePeriod {
        get { SkincarePeriod(rawValue: periodRaw) ?? .mattina }
        set { periodRaw = newValue.rawValue }
    }

    var completedStepIds: Set<String> {
        get {
            Set(completedStepIdsRaw.split(separator: ",").map(String.init))
        }
        set {
            completedStepIdsRaw = newValue.sorted().joined(separator: ",")
        }
    }
}
