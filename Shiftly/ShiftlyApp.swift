import SwiftUI
import SwiftData

@main
struct ShiftlyApp: App {
    @AppStorage("appearance") private var appearance: String = "system"

    // 🔑 SwiftData container
    private let container: ModelContainer = {
        let schema = Schema([
            ShiftDayModel.self,
            UserPattern.self
        ])

        return try! ModelContainer(for: schema)
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(
                    appearance == "system" ? nil :
                    appearance == "light" ? .light : .dark
                )
        }
        .modelContainer(container) // ✅ TO JE KLJUČNO
    }
}
