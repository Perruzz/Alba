import Foundation
import SwiftData

@Model
final class SapEvent {
    var id: UUID = UUID()
    var date: Date = Date()
    var actionRaw: String = SapAction.mealLogged.rawValue
    var points: Int = 15
    var note: String = ""

    init(date: Date = Date(), action: SapAction, points: Int? = nil, note: String = "") {
        self.date = date
        self.actionRaw = action.rawValue
        self.points = points ?? action.defaultPoints
        self.note = note.isEmpty ? action.displayTitle : note
    }

    var action: SapAction {
        get { SapAction(rawValue: actionRaw) ?? .mealLogged }
        set { actionRaw = newValue.rawValue }
    }
}

@Model
final class WeeklyReportRecord {
    var id: UUID = UUID()
    var generatedAt: Date = Date()
    var weekStart: Date = Date()
    var weekEnd: Date = Date()
    var balanceScore: Int = 75
    var summaryHeadline: String = ""
    var pdfRelativePath: String = ""
    var jsonSnapshotData: Data?

    init(
        generatedAt: Date = Date(),
        weekStart: Date,
        weekEnd: Date,
        balanceScore: Int,
        summaryHeadline: String,
        pdfRelativePath: String,
        jsonSnapshotData: Data? = nil
    ) {
        self.generatedAt = generatedAt
        self.weekStart = weekStart
        self.weekEnd = weekEnd
        self.balanceScore = balanceScore
        self.summaryHeadline = summaryHeadline
        self.pdfRelativePath = pdfRelativePath
        self.jsonSnapshotData = jsonSnapshotData
    }
}
