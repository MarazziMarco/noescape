import Foundation
import SwiftData

@MainActor
protocol StatisticsServicing {
    func recordDailyRollup(for day: Date) throws
    func weeklyEntries(endingOn day: Date) throws -> [StatEntry]
}

@MainActor
struct StatisticsService: StatisticsServicing {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func recordDailyRollup(for day: Date) throws {
        // Aggregation implemented in S7.
    }

    func weeklyEntries(endingOn day: Date) throws -> [StatEntry] {
        let descriptor = FetchDescriptor<StatEntry>(sortBy: [SortDescriptor(\.day)])
        return try context.fetch(descriptor)
    }
}
