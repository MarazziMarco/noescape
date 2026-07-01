import Foundation
import SwiftData

@Model
final class StatEntry {
    @Attribute(.unique) var day: Date          // start-of-day
    var completedCount: Int
    var avgCompletionMinutes: Double
    var success: Bool

    init(
        day: Date,
        completedCount: Int = 0,
        avgCompletionMinutes: Double = 0,
        success: Bool = false
    ) {
        self.day = day
        self.completedCount = completedCount
        self.avgCompletionMinutes = avgCompletionMinutes
        self.success = success
    }
}
