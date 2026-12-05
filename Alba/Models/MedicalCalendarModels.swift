import Foundation
import SwiftData

@Model
final class MedicalAppointment {
    var id: UUID = UUID()
    var title: String = ""
    var specialistName: String = ""
    var location: String = ""
    var scheduledAt: Date = Date()
    var categoryRaw: String = AppointmentCategory.visitaSpecialistica.rawValue
    var preparationNotes: String = ""
    var attachmentRelativePath: String?
    var reminderMinutesBefore: Int = 1440 // 24 ore prima
    var notificationIdentifier: String = UUID().uuidString
    var isCompleted: Bool = false

    init(
        title: String,
        specialistName: String = "",
        location: String = "",
        scheduledAt: Date,
        category: AppointmentCategory,
        preparationNotes: String = "",
        attachmentRelativePath: String? = nil,
        reminderMinutesBefore: Int = 1440,
        isCompleted: Bool = false
    ) {
        self.title = title
        self.specialistName = specialistName
        self.location = location
        self.scheduledAt = scheduledAt
        self.categoryRaw = category.rawValue
        self.preparationNotes = preparationNotes
        self.attachmentRelativePath = attachmentRelativePath
        self.reminderMinutesBefore = reminderMinutesBefore
        self.isCompleted = isCompleted
    }

    var category: AppointmentCategory {
        get { AppointmentCategory(rawValue: categoryRaw) ?? .visitaSpecialistica }
        set { categoryRaw = newValue.rawValue }
    }
}
