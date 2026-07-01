import Foundation

/// Seeds a handful of sample tasks via the provided `TaskServicing`.
/// Call this only when `todaysTasks()` returns an empty array.
@MainActor
func seedSampleTasks(using service: TaskServicing) {
    let today = Date.now
    let samples: [(String, String?, Priority, TaskCategory, Bool)] = [
        ("Review lecture notes", "Chapter 4 – Algorithms", .high, .study, false),
        ("Morning run", "30 min easy pace", .medium, .fitness, true),
        ("Reply to emails", nil, .medium, .work, false),
        ("Buy groceries", "Milk, eggs, bread", .low, .errands, false)
    ]

    for (title, detail, priority, category, done) in samples {
        let item = TaskItem(
            title: title,
            detail: detail,
            priority: priority,
            category: category,
            dueDate: today,
            isDone: done,
            completedAt: done ? today : nil
        )
        try? service.add(item)
    }
}
