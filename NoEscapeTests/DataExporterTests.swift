import XCTest
import Foundation
@testable import NoEscape

final class DataExporterTests: XCTestCase {

    private func makeTask(title: String, priority: Priority = .high,
                          category: TaskCategory = .work, isDone: Bool = false) -> TaskItem {
        TaskItem(
            title: title,
            detail: "Detail for \(title)",
            priority: priority,
            category: category,
            dueDate: Date(timeIntervalSince1970: 1_700_000_000),
            isDone: isDone
        )
    }

    func test_jsonData_encodesCorrectCount() throws {
        let tasks = [makeTask(title: "Task A"), makeTask(title: "Task B", isDone: true)]
        let data = try DataExporter.jsonData(from: tasks)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode([DataExporter.ExportedTask].self, from: data)
        XCTAssertEqual(decoded.count, 2)
    }

    func test_jsonData_preservesTitle() throws {
        let tasks = [makeTask(title: "My Task")]
        let data = try DataExporter.jsonData(from: tasks)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode([DataExporter.ExportedTask].self, from: data)
        XCTAssertEqual(decoded.first?.title, "My Task")
    }

    func test_jsonData_preservesIsDone() throws {
        let tasks = [makeTask(title: "Done", isDone: true), makeTask(title: "Pending", isDone: false)]
        let data = try DataExporter.jsonData(from: tasks)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode([DataExporter.ExportedTask].self, from: data)
        // Order may vary due to .sortedKeys; check both
        let titles = decoded.map(\.title)
        let doneTask = decoded.first { $0.title == "Done" }
        let pendingTask = decoded.first { $0.title == "Pending" }
        XCTAssertTrue(titles.contains("Done"))
        XCTAssertTrue(titles.contains("Pending"))
        XCTAssertEqual(doneTask?.isDone, true)
        XCTAssertEqual(pendingTask?.isDone, false)
    }

    func test_jsonData_preservesPriorityRaw() throws {
        let tasks = [makeTask(title: "High Prio", priority: .high)]
        let data = try DataExporter.jsonData(from: tasks)
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        let decoded = try decoder.decode([DataExporter.ExportedTask].self, from: data)
        XCTAssertEqual(decoded.first?.priority, Priority.high.rawValue)
    }

    func test_jsonData_emptyArray_encodesEmptyJSON() throws {
        let data = try DataExporter.jsonData(from: [])
        let decoded = try JSONDecoder().decode([DataExporter.ExportedTask].self, from: data)
        XCTAssertTrue(decoded.isEmpty)
    }

    func test_jsonData_isPrettyPrinted() throws {
        let tasks = [makeTask(title: "Formatted")]
        let data = try DataExporter.jsonData(from: tasks)
        let string = String(data: data, encoding: .utf8) ?? ""
        // Pretty-printed JSON contains newlines
        XCTAssertTrue(string.contains("\n"), "Expected pretty-printed JSON with newlines")
    }
}
