import SwiftUI

struct SettingsView: View {
    @ObservedObject private var settings = AppSettings.shared
    @AppStorage("appearance") private var appearance: String = "system"

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Appearance") {
                    Picker("Theme", selection: $appearance) {
                        Text("System").tag("system")
                        Text("Light").tag("light")
                        Text("Dark").tag("dark")
                    }
                    .pickerStyle(.segmented)
                }

                Section("Notifications") {
                    Toggle("Enable Notifications", isOn: $settings.notificationsEnabled)
                }

                Section("Shift Starts at") {
                    DatePicker("Morning Shift", selection: $settings.morningTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)

                    DatePicker("Afternoon Shift", selection: $settings.afternoonTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)

                    DatePicker("Night Shift", selection: $settings.nightTime, displayedComponents: .hourAndMinute)
                        .datePickerStyle(.compact)
                }
            }
            .navigationTitle("Settings")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}
