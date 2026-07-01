import Foundation
import SwiftData

@Model
final class DailySession {
    @Attribute(.unique) var day: Date          // start-of-day
    var tasksPlanned: Int
    var tasksCompleted: Int
    var focusUnlockedAt: Date?

    init(
        day: Date,
        tasksPlanned: Int = 0,
        tasksCompleted: Int = 0,
        focusUnlockedAt: Date? = nil
    ) {
        self.day = day
        self.tasksPlanned = tasksPlanned
        self.tasksCompleted = tasksCompleted
        self.focusUnlockedAt = focusUnlockedAt
    }
}
