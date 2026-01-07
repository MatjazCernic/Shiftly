import SwiftUI
import SwiftData

struct PatternSettingsView: View {
    @Environment(\.modelContext) private var context

    @State private var selectedPattern: [ShiftType] = Array(repeating: .morning, count: 8)
    @State private var useEightDays: Bool = false

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section("Pattern Length") {
                    Toggle("Use 8-day pattern", isOn: $useEightDays)
                }

                Section("Shifts") {
                    ForEach(0..<(useEightDays ? 8 : 7), id: \.self) { index in
                        Picker("Day \(index + 1)", selection: $selectedPattern[index]) {
                            ForEach(ShiftType.allCases, id: \.self) { type in
                                Text(type.rawValue.capitalized)
                            }
                        }
                        .pickerStyle(.segmented)
                    }
                }

                Section {
                    Button("Save Pattern") {
                        savePattern()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .navigationTitle("Pattern Settings")
            .onAppear {
                loadExistingPattern()
            }
        }
    }

    private func loadExistingPattern() {
        // Try fetching the first UserPattern
        let request = FetchDescriptor<UserPattern>(sortBy: [])
        if let existing = try? context.fetch(request).first {
            selectedPattern = existing.pattern
            useEightDays = existing.pattern.count == 8
            while selectedPattern.count < 8 { selectedPattern.append(.morning) }
        }
    }

    private func savePattern() {
        // Fetch existing pattern or create new
        let request = FetchDescriptor<UserPattern>(sortBy: [])
        let userPattern: UserPattern
        if let existing = try? context.fetch(request).first {
            userPattern = existing
        } else {
            userPattern = UserPattern(pattern: selectedPattern)
            context.insert(userPattern)
        }

        let length = useEightDays ? 8 : 7
        userPattern.pattern = Array(selectedPattern.prefix(length))

        do {
            try context.save()
            dismiss()
        } catch {
            print("Failed to save pattern:", error)
        }
    }
}
