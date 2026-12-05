import Foundation
import SwiftData

@Model
final class LabReport {
    var id: UUID = UUID()
    var title: String = "Referto ematochimico"
    var date: Date = Date()
    var sourceTypeRaw: String = LabSourceType.manual.rawValue
    var laboratoryName: String = ""
    var attachmentRelativePath: String?
    var extractedRawText: String = ""
    var notes: String = ""

    @Relationship(deleteRule: .cascade, inverse: \LabResult.report)
    var results: [LabResult] = []

    init(
        title: String,
        date: Date = Date(),
        sourceType: LabSourceType = .manual,
        laboratoryName: String = "",
        attachmentRelativePath: String? = nil,
        extractedRawText: String = "",
        notes: String = ""
    ) {
        self.title = title
        self.date = date
        self.sourceTypeRaw = sourceType.rawValue
        self.laboratoryName = laboratoryName
        self.attachmentRelativePath = attachmentRelativePath
        self.extractedRawText = extractedRawText
        self.notes = notes
    }

    var sourceType: LabSourceType {
        get { LabSourceType(rawValue: sourceTypeRaw) ?? .manual }
        set { sourceTypeRaw = newValue.rawValue }
    }
}

@Model
final class LabResult {
    var id: UUID = UUID()
    var markerKey: String = ""
    var displayName: String = ""
    var categoryRaw: String = LabCategory.cardiovascolare.rawValue
    var value: Double = 0
    var unit: String = ""
    var recordedAt: Date = Date()
    var report: LabReport?

    init(
        markerKey: String,
        displayName: String,
        category: LabCategory,
        value: Double,
        unit: String,
        recordedAt: Date = Date(),
        report: LabReport? = nil
    ) {
        self.markerKey = markerKey
        self.displayName = displayName
        self.categoryRaw = category.rawValue
        self.value = value
        self.unit = unit
        self.recordedAt = recordedAt
        self.report = report
    }

    var category: LabCategory {
        get { LabCategory(rawValue: categoryRaw) ?? .cardiovascolare }
        set { categoryRaw = newValue.rawValue }
    }
}

@Model
final class VitalSignEntry {
    var id: UUID = UUID()
    var recordedAt: Date = Date()
    var systolicMmHg: Int = 118
    var diastolicMmHg: Int = 76
    var spo2Percent: Double = 98.0
    var heartRateBPM: Int = 66
    var notes: String = ""

    init(
        recordedAt: Date = Date(),
        systolicMmHg: Int,
        diastolicMmHg: Int,
        spo2Percent: Double,
        heartRateBPM: Int,
        notes: String = ""
    ) {
        self.recordedAt = recordedAt
        self.systolicMmHg = systolicMmHg
        self.diastolicMmHg = diastolicMmHg
        self.spo2Percent = spo2Percent
        self.heartRateBPM = heartRateBPM
        self.notes = notes
    }
}
