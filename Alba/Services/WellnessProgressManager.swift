import Foundation
import SwiftData
import SwiftUI

struct SapToastPayload: Identifiable, Equatable {
    let id = UUID()
    let points: Int
    let reason: String
}

@Observable
@MainActor
final class WellnessProgressManager {
    var activeToast: SapToastPayload?
    var treeBurstToken: Int = 0

    private var dismissTask: Task<Void, Never>?

    func awardSap(
        action: SapAction,
        points: Int? = nil,
        note: String = "",
        in context: ModelContext
    ) {
        let earned = points ?? action.defaultPoints
        let event = SapEvent(date: Date(), action: action, points: earned, note: note)
        context.insert(event)
        try? context.save()

        treeBurstToken += 1
        HapticService.shared.playTreeGrowth()
        showToast(points: earned, reason: note.isEmpty ? action.displayTitle : note)
    }

    func showToast(points: Int, reason: String) {
        dismissTask?.cancel()
        withAnimation(AlbaMotion.snappy) {
            activeToast = SapToastPayload(points: points, reason: reason)
        }
        dismissTask = Task {
            try? await Task.sleep(nanoseconds: 2_600_000_000)
            guard !Task.isCancelled else { return }
            withAnimation(AlbaMotion.gentle) {
                activeToast = nil
            }
        }
    }
}
