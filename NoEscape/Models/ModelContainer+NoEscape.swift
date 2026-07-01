import SwiftData

extension ModelContainer {
    /// Single source of truth for the app's persisted types.
    static let noEscapeSchema = Schema([
        TaskItem.self,
        UserProfile.self,
        Badge.self,
        DailySession.self,
        StatEntry.self
    ])

    /// App-wide persistent container.
    static let noEscape: ModelContainer = {
        do {
            return try ModelContainer(for: noEscapeSchema)
        } catch {
            fatalError("Failed to create ModelContainer: \(error)")
        }
    }()
}
