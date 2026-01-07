import Foundation
import SwiftData

@Model
class UserPattern {
    @Attribute(.unique) var id: UUID
    var patternRaw: [String]

    // Computed property used everywhere in the app
    var pattern: [ShiftType] {
        get {
            patternRaw.compactMap { ShiftType(rawValue: $0) }
        }
        set {
            patternRaw = newValue.map { $0.rawValue }
        }
    }

    init(pattern: [ShiftType]) {
        self.id = UUID()
        self.patternRaw = pattern.map { $0.rawValue }
    }
}
