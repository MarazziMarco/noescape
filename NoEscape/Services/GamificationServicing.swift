import Foundation
import SwiftData

@MainActor
protocol GamificationServicing {
    /// XP granted for completing a task of the given priority.
    func xp(for priority: Priority) -> Int
    /// Level derived from total XP.
    func level(forTotalXP xp: Int) -> Int
}

@MainActor
struct GamificationService: GamificationServicing {
    func xp(for priority: Priority) -> Int {
        switch priority {
        case .low: 10
        case .medium: 20
        case .high: 30
        }
    }

    func level(forTotalXP xp: Int) -> Int {
        max(1, xp / 100 + 1)
    }
}
