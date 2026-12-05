import Foundation

struct WellnessTreeSnapshot: Sendable, Equatable {
    let totalSap: Int
    let todaySap: Int
    let weekSap: Int
    let dailySoftGoal: Int
    let weeklySoftGoal: Int
    let stage: TreeStage
    let progressToNextStage: Double
    let sapNeededForNextStage: Int
    let gentleStreakDays: Int
    let isInAutumnalRest: Bool
}

enum WellnessTreeEngine {
    static let dailySoftGoal = 55
    static let weeklySoftGoal = 280

    static func stage(forTotalSap sap: Int) -> TreeStage {
        let clamped = max(0, sap)
        var current = TreeStage.seme
        for candidate in TreeStage.allCases {
            if clamped >= candidate.minSap {
                current = candidate
            }
        }
        return current
    }

    static func progressToNextStage(totalSap: Int) -> (progress: Double, remaining: Int) {
        let current = stage(forTotalSap: totalSap)
        guard let next = current.nextStage else {
            return (1.0, 0)
        }
        let span = max(1, next.minSap - current.minSap)
        let earned = max(0, totalSap - current.minSap)
        let progress = min(1.0, Double(earned) / Double(span))
        let remaining = max(0, next.minSap - totalSap)
        return (progress, remaining)
    }

    static func evaluate(
        events: [(date: Date, points: Int)],
        referenceDate: Date = Date()
    ) -> WellnessTreeSnapshot {
        let cal = Calendar.current
        let today = referenceDate.startOfDay
        let weekStart = today.addingDays(-6)

        let totalSap = events.reduce(0) { $0 + max(0, $1.points) }
        let todaySap = events
            .filter { cal.isDate($0.date, inSameDayAs: today) }
            .reduce(0) { $0 + max(0, $1.points) }
        let weekSap = events
            .filter { $0.date >= weekStart && $0.date <= referenceDate }
            .reduce(0) { $0 + max(0, $1.points) }

        let activeDays = Set(events.filter { $0.points > 0 }.map { $0.date.startOfDay })
        var streak = 0
        var cursor = today
        if !activeDays.contains(cursor), activeDays.contains(today.addingDays(-1)) {
            cursor = today.addingDays(-1)
        }
        while activeDays.contains(cursor) {
            streak += 1
            cursor = cursor.addingDays(-1)
        }

        // Riposo autunnale non punitivo: l'utente ha già iniziato il percorso,
        // ma negli ultimi 2 giorni (ieri e oggi) non ha registrato eventi.
        let hasRecentActivity = activeDays.contains(today) || activeDays.contains(today.addingDays(-1))
        let isInRest = !events.isEmpty && !hasRecentActivity

        let currentStage = stage(forTotalSap: totalSap)
        let (progress, remaining) = progressToNextStage(totalSap: totalSap)

        return WellnessTreeSnapshot(
            totalSap: totalSap,
            todaySap: todaySap,
            weekSap: weekSap,
            dailySoftGoal: dailySoftGoal,
            weeklySoftGoal: weeklySoftGoal,
            stage: currentStage,
            progressToNextStage: progress,
            sapNeededForNextStage: remaining,
            gentleStreakDays: streak,
            isInAutumnalRest: isInRest
        )
    }
}
