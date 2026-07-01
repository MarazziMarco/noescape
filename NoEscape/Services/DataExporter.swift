import Foundation

enum DataExporter {
    struct ExportedTask: Codable {
        let title: String
        let detail: String?
        let priority: String
        let category: String
        let dueDate: Date
        let isDone: Bool
    }

    static func jsonData(from tasks: [TaskItem]) throws -> Data {
        let items = tasks.map {
            ExportedTask(
                title: $0.title,
                detail: $0.detail,
                priority: $0.priorityRaw,
                category: $0.categoryRaw,
                dueDate: $0.dueDate,
                isDone: $0.isDone
            )
        }
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        encoder.dateEncodingStrategy = .iso8601
        return try encoder.encode(items)
    }
}
