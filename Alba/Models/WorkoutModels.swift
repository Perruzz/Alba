import Foundation
import SwiftData

@Model
final class WorkoutLog {
    var id: UUID = UUID()
    var date: Date = Date()
    var routineId: String = ""
    var title: String = ""
    var categoryRaw: String = WorkoutCategory.yoga.rawValue
    var durationSeconds: Int = 420
    var estimatedCalories: Int = 45
    var perceivedEffort: Int = 3 // 1...5
    var notes: String = ""

    init(
        date: Date = Date(),
        routineId: String,
        title: String,
        category: WorkoutCategory,
        durationSeconds: Int,
        estimatedCalories: Int,
        perceivedEffort: Int = 3,
        notes: String = ""
    ) {
        self.date = date
        self.routineId = routineId
        self.title = title
        self.categoryRaw = category.rawValue
        self.durationSeconds = durationSeconds
        self.estimatedCalories = estimatedCalories
        self.perceivedEffort = perceivedEffort
        self.notes = notes
    }

    var category: WorkoutCategory {
        get { WorkoutCategory(rawValue: categoryRaw) ?? .yoga }
        set { categoryRaw = newValue.rawValue }
    }
}
