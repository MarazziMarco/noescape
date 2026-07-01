import Foundation
import SwiftData

@Model
final class TaskItem {
    @Attribute(.unique) var id: UUID
    var title: String
    var detail: String?
    var priorityRaw: String
    var categoryRaw: String
    var dueDate: Date
    var isDone: Bool
    var completedAt: Date?
    var xpAwarded: Int
    var createdAt: Date

    init(
        id: UUID = UUID(),
        title: String,
        detail: String? = nil,
        priority: Priority = .medium,
        category: TaskCategory = .other,
        dueDate: Date,
        isDone: Bool = false,
        completedAt: Date? = nil,
        xpAwarded: Int = 0,
        createdAt: Date = .now
    ) {
        self.id = id
        self.title = title
        self.detail = detail
        self.priorityRaw = priority.rawValue
        self.categoryRaw = category.rawValue
        self.dueDate = dueDate
        self.isDone = isDone
        self.completedAt = completedAt
        self.xpAwarded = xpAwarded
        self.createdAt = createdAt
    }

    var priority: Priority {
        get { Priority(rawValue: priorityRaw) ?? .medium }
        set { priorityRaw = newValue.rawValue }
    }

    var category: TaskCategory {
        get { TaskCategory(rawValue: categoryRaw) ?? .other }
        set { categoryRaw = newValue.rawValue }
    }
}
