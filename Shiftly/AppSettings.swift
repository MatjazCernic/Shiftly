import SwiftUI
import Combine

final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @Published var notificationsEnabled: Bool {
        didSet { UserDefaults.standard.set(notificationsEnabled, forKey: "notificationsEnabled") }
    }

    @Published var morningTime: Date {
        didSet { UserDefaults.standard.set(morningTime.timeIntervalSince1970, forKey: "morningTime") }
    }
    @Published var afternoonTime: Date {
        didSet { UserDefaults.standard.set(afternoonTime.timeIntervalSince1970, forKey: "afternoonTime") }
    }
    @Published var nightTime: Date {
        didSet { UserDefaults.standard.set(nightTime.timeIntervalSince1970, forKey: "nightTime") }
    }

    private init() {
        self.notificationsEnabled = UserDefaults.standard.object(forKey: "notificationsEnabled") as? Bool ?? true

        if let morningInterval = UserDefaults.standard.object(forKey: "morningTime") as? TimeInterval {
            self.morningTime = Date(timeIntervalSince1970: morningInterval)
        } else {
            self.morningTime = Calendar.current.date(bySettingHour: 7, minute: 0, second: 0, of: Date())!
        }

        if let afternoonInterval = UserDefaults.standard.object(forKey: "afternoonTime") as? TimeInterval {
            self.afternoonTime = Date(timeIntervalSince1970: afternoonInterval)
        } else {
            self.afternoonTime = Calendar.current.date(bySettingHour: 13, minute: 0, second: 0, of: Date())!
        }

        if let nightInterval = UserDefaults.standard.object(forKey: "nightTime") as? TimeInterval {
            self.nightTime = Date(timeIntervalSince1970: nightInterval)
        } else {
            self.nightTime = Calendar.current.date(bySettingHour: 21, minute: 0, second: 0, of: Date())!
        }
    }
}
