import SwiftUI
import SwiftData

struct EditShiftView: View {
    let shiftDay: ShiftDayModel
    @State private var note: String
    @State private var shift: ShiftType

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    init(shiftDay: ShiftDayModel) {
        self.shiftDay = shiftDay
        _note = State(initialValue: shiftDay.note)
        _shift = State(initialValue: shiftDay.shift)
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Shift", selection: $shift) {
                    ForEach(ShiftType.allCases, id: \.self) { shiftType in
                        Text(shiftType.rawValue.capitalized)
                    }
                }
                .pickerStyle(.segmented)
                TextField("Note", text: $note)
            }
            .navigationTitle(shiftDay.date.formatted(date: .abbreviated, time: .omitted))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        NotificationManager.removeNotification(for: shiftDay.id)
                        shiftDay.shift = shift
                        shiftDay.note = note
                        try? context.save()
                        NotificationManager.schedule(for: shiftDay)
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
