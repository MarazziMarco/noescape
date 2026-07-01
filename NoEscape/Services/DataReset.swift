import SwiftData

enum DataReset {
    /// Deletes all persisted objects. Caller handles SelectionStore/AppStorage/shields.
    @MainActor
    static func wipe(context: ModelContext) throws {
        try context.delete(model: TaskItem.self)
        try context.delete(model: UserProfile.self)
        try context.delete(model: Badge.self)
        try context.delete(model: DailySession.self)
        try context.delete(model: StatEntry.self)
        try context.save()
    }
}
