import Foundation
import UserNotifications

enum NotificationManager {

    // MARK: Permission
    static func requestPermission() {
        UNUserNotificationCenter.current().requestAuthorization(
            options: [.alert, .sound, .badge]
        ) { granted, error in
            if let error = error {
                print("Notification permission error:", error)
            }
        }
    }

    // MARK: Remove notification
    static func removeNotification(for id: UUID) {
        UNUserNotificationCenter.current()
            .removePendingNotificationRequests(withIdentifiers: [id.uuidString])
    }

    // MARK: Schedule notification
    static func schedule(for day: ShiftDayModel) {
        let settings = AppSettings.shared
        guard settings.notificationsEnabled else { return }

        let shiftHour: Int
        switch day.shift {
        case .morning:
            shiftHour = Calendar.current.component(.hour, from: settings.morningTime)
        case .afternoon:
            shiftHour = Calendar.current.component(.hour, from: settings.afternoonTime)
        case .night:
            shiftHour = Calendar.current.component(.hour, from: settings.nightTime)
        case .off:
            return
        }

        let calendar = Calendar.current
        var components = calendar.dateComponents([.year, .month, .day], from: day.date)
        var alarmHour = shiftHour - 1

        // handle previous day if alarmHour < 0
        if alarmHour < 0 {
            guard let prevDate = calendar.date(byAdding: .day, value: -1, to: day.date) else { return }
            components = calendar.dateComponents([.year, .month, .day], from: prevDate)
            alarmHour = 23
        }

        components.hour = alarmHour
        components.minute = 0

        guard let triggerDate = calendar.date(from: components) else { return }

        let content = UNMutableNotificationContent()
        content.title = "Shift Reminder"
        content.body = "\(day.shift.rawValue.capitalized) shift starts in 1 hour"
        content.sound = .default

        let trigger = UNCalendarNotificationTrigger(
            dateMatching: calendar.dateComponents([.year, .month, .day, .hour, .minute], from: triggerDate),
            repeats: false
        )

        let request = UNNotificationRequest(identifier: day.id.uuidString, content: content, trigger: trigger)

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Failed to schedule notification for \(day.shift.rawValue) shift on \(day.date): \(error)")
            } else {
                print("Notification scheduled for \(day.shift.rawValue) shift on \(day.date)")
            }
        }
    }
}
