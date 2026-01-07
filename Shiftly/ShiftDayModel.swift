import Foundation
import SwiftData

@Model
class ShiftDayModel: Identifiable {
    @Attribute(.unique) var id: UUID = UUID()
    var date: Date
    var shiftRaw: String
    var note: String

    var shift: ShiftType {
        get { ShiftType(rawValue: shiftRaw) ?? .morning }
        set { shiftRaw = newValue.rawValue }
    }

    init(date: Date, shift: ShiftType, note: String = "") {
        self.date = date
        self.shiftRaw = shift.rawValue
        self.note = note
    }
}
