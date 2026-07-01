import Foundation

@MainActor
@Observable
final class TaskEditorViewModel {

    // MARK: - Form state

    var title: String = ""
    var notes: String = ""
    var priority: Priority = .medium
    var category: TaskCategory = .other
    var date: Date = .now
    var time: Date = .now

    // MARK: - Dependencies

    private let tasks: TaskServicing

    // MARK: - Init

    init(tasks: TaskServicing) {
        self.tasks = tasks
    }

    // MARK: - Computed

    var canSave: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    // MARK: - Methods

    /// Merges the year/month/day from `date` with the hour/minute from `time`.
    func combinedDueDate() -> Date {
        let cal = Calendar.current
        let dateComponents = cal.dateComponents([.year, .month, .day], from: date)
        let timeComponents = cal.dateComponents([.hour, .minute], from: time)

        var merged = DateComponents()
        merged.year = dateComponents.year
        merged.month = dateComponents.month
        merged.day = dateComponents.day
        merged.hour = timeComponents.hour
        merged.minute = timeComponents.minute
        merged.second = 0

        return cal.date(from: merged) ?? date
    }

    /// Builds a `TaskItem` and persists it via `TaskServicing`.
    func save() throws {
        let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let detail: String? = notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? nil
            : notes.trimmingCharacters(in: .whitespacesAndNewlines)

        let task = TaskItem(
            title: trimmedTitle,
            detail: detail,
            priority: priority,
            category: category,
            dueDate: combinedDueDate()
        )

        try tasks.add(task)
    }
}
