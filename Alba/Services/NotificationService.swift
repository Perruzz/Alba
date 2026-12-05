import Foundation
import UserNotifications

enum NotificationService {
    static let weeklyReportIdentifier = "alba.weekly.sunday.protocol"

    static func requestAuthorization() async -> Bool {
        let center = UNUserNotificationCenter.current()
        do {
            return try await center.requestAuthorization(options: [.alert, .sound, .badge])
        } catch {
            return false
        }
    }

    static func scheduleWeeklySundayProtocol(
        weekday: Int = 1,
        hour: Int = 9,
        minute: Int = 0
    ) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [weeklyReportIdentifier])

        let content = UNMutableNotificationContent()
        content.title = "Il tuo Protocollo Settimanale Alba è pronto"
        content.body = "Buona domenica! Apri Alba per consultare ed esportare in PDF il bilancio della settimana e il piano per i prossimi giorni."
        content.sound = .default

        var components = DateComponents()
        components.weekday = weekday // 1 = Domenica
        components.hour = hour
        components.minute = minute

        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: true)
        let request = UNNotificationRequest(
            identifier: weeklyReportIdentifier,
            content: content,
            trigger: trigger
        )
        try? await center.add(request)
    }

    static func cancelWeeklySundayProtocol() {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [weeklyReportIdentifier])
    }

    static func scheduleAppointmentReminder(
        identifier: String,
        title: String,
        scheduledAt: Date,
        minutesBefore: Int,
        preparationNotes: String
    ) async {
        let center = UNUserNotificationCenter.current()
        center.removePendingNotificationRequests(withIdentifiers: [identifier])

        guard minutesBefore >= 0 else { return }
        let fireDate = scheduledAt.addingTimeInterval(TimeInterval(-minutesBefore * 60))
        guard fireDate > Date() else { return }

        let content = UNMutableNotificationContent()
        content.title = "Promemoria visita: \(title)"
        content.body = preparationNotes.isEmpty
            ? "Appuntamento previsto per \(scheduledAt.italianDateTime)."
            : "Appuntamento \(scheduledAt.italianDateTime) · Nota: \(preparationNotes)"
        content.sound = .default

        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: fireDate)
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: identifier, content: content, trigger: trigger)
        try? await center.add(request)
    }

    static func cancelAppointmentReminder(identifier: String) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [identifier])
    }
}
