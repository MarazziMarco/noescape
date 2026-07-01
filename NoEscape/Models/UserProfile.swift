import Foundation
import SwiftData

@Model
final class UserProfile {
    @Attribute(.unique) var id: UUID
    var name: String
    var level: Int
    var totalXP: Int
    var currentStreak: Int
    var longestStreak: Int
    var lastActiveDay: Date?

    init(
        id: UUID = UUID(),
        name: String,
        level: Int = 1,
        totalXP: Int = 0,
        currentStreak: Int = 0,
        longestStreak: Int = 0,
        lastActiveDay: Date? = nil
    ) {
        self.id = id
        self.name = name
        self.level = level
        self.totalXP = totalXP
        self.currentStreak = currentStreak
        self.longestStreak = longestStreak
        self.lastActiveDay = lastActiveDay
    }
}
