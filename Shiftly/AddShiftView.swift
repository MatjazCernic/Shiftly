import SwiftUI
import SwiftData

struct AddShiftView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @State private var selectedDate: Date
    @State private var selectedShift: ShiftType = .morning
    @State private var note: String = ""

    init(preselectedDate: Date?) {
        _selectedDate = State(initialValue: preselectedDate ?? Date())
    }

    var body: some View {
        NavigationStack {
            Form {
                DatePicker("Date", selection: $selectedDate, displayedComponents: [.date])
                Picker("Shift", selection: $selectedShift) {
                    ForEach(ShiftType.allCases, id: \.self) { shift in
                        Text(shift.rawValue.capitalized)
                    }
                }
                .pickerStyle(.segmented)
                TextField("Note", text: $note)
            }
            .navigationTitle("Add Day")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        let newDay = ShiftDayModel(date: selectedDate, shift: selectedShift, note: note)
                        context.insert(newDay)
                        try? context.save()
                        NotificationManager.schedule(for: newDay)
                        dismiss()
                    }
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}
