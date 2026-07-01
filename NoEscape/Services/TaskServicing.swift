import Foundation
import SwiftData

@MainActor
protocol TaskServicing {
    func todaysTasks() throws -> [TaskItem]
    func incompleteCount() throws -> Int
    func add(_ task: TaskItem) throws
    func delete(_ task: TaskItem) throws
    func setDone(_ task: TaskItem, done: Bool) throws
}

@MainActor
struct TaskService: TaskServicing {
    private let context: ModelContext

    init(context: ModelContext) {
        self.context = context
    }

    func todaysTasks() throws -> [TaskItem] {
        let calendar = Calendar.current
        let start = calendar.startOfDay(for: .now)
        guard let end = calendar.date(byAdding: .day, value: 1, to: start) else { return [] }
        let predicate = #Predicate<TaskItem> { $0.dueDate >= start && $0.dueDate < end }
        let descriptor = FetchDescriptor<TaskItem>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.priorityRaw, order: .reverse), SortDescriptor(\.createdAt)]
        )
        return try context.fetch(descriptor)
    }

    func incompleteCount() throws -> Int {
        try todaysTasks().filter { !$0.isDone }.count
    }

    func add(_ task: TaskItem) throws {
        context.insert(task)
        try context.save()
    }

    func delete(_ task: TaskItem) throws {
        context.delete(task)
        try context.save()
    }

    func setDone(_ task: TaskItem, done: Bool) throws {
        task.isDone = done
        task.completedAt = done ? .now : nil
        try context.save()
    }
}
