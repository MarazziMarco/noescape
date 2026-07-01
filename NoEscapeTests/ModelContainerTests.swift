import XCTest
import SwiftData
@testable import NoEscape

final class ModelContainerTests: XCTestCase {
    private var container: ModelContainer!

    override func setUpWithError() throws {
        try super.setUpWithError()
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        container = try MainActor.assumeIsolated {
            try ModelContainer(for: ModelContainer.noEscapeSchema, configurations: config)
        }
    }

    override func tearDown() {
        container = nil
        super.tearDown()
    }

    @MainActor
    func test_insertAndFetch_taskItem() throws {
        let context = container.mainContext
        let task = TaskItem(title: "Write report", priority: .high, category: .work, dueDate: .now)
        context.insert(task)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<TaskItem>())
        XCTAssertEqual(fetched.count, 1)
        XCTAssertEqual(fetched.first?.title, "Write report")
        XCTAssertFalse(fetched.first?.isDone ?? true)
    }

    @MainActor
    func test_userProfile_defaults() throws {
        let context = container.mainContext
        let profile = UserProfile(name: "Marco")
        context.insert(profile)
        try context.save()

        let fetched = try context.fetch(FetchDescriptor<UserProfile>()).first
        XCTAssertEqual(fetched?.level, 1)
        XCTAssertEqual(fetched?.totalXP, 0)
    }
}
