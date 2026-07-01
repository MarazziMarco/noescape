import XCTest
import SwiftData
@testable import NoEscape

@MainActor
final class DataResetTests: XCTestCase {
    private var container: ModelContainer!

    override func setUpWithError() throws {
        try super.setUpWithError()
        container = try ModelContainer(
            for: ModelContainer.noEscapeSchema,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    override func tearDown() {
        container = nil
        super.tearDown()
    }

    func test_wipe_deletesAllTaskItems() throws {
        let context = container.mainContext
        let task = TaskItem(title: "Test Task", priority: .medium, category: .work, dueDate: .now)
        context.insert(task)
        try context.save()

        // Verify item exists
        let before = try context.fetch(FetchDescriptor<TaskItem>())
        XCTAssertEqual(before.count, 1)

        try DataReset.wipe(context: context)

        let after = try context.fetch(FetchDescriptor<TaskItem>())
        XCTAssertTrue(after.isEmpty)
    }

    func test_wipe_deletesUserProfiles() throws {
        let context = container.mainContext
        let profile = UserProfile(name: "Marco")
        context.insert(profile)
        try context.save()

        try DataReset.wipe(context: context)

        let after = try context.fetch(FetchDescriptor<UserProfile>())
        XCTAssertTrue(after.isEmpty)
    }

    func test_wipe_deletesBothTasksAndProfiles() throws {
        let context = container.mainContext
        let task = TaskItem(title: "Task", priority: .low, category: .fitness, dueDate: .now)
        let profile = UserProfile(name: "Test User")
        context.insert(task)
        context.insert(profile)
        try context.save()

        try DataReset.wipe(context: context)

        let tasks = try context.fetch(FetchDescriptor<TaskItem>())
        let profiles = try context.fetch(FetchDescriptor<UserProfile>())
        XCTAssertTrue(tasks.isEmpty)
        XCTAssertTrue(profiles.isEmpty)
    }

    func test_wipe_deletesBadgesAndSessions() throws {
        let context = container.mainContext
        let badge = Badge(key: "first", title: "First", detail: "Detail", iconSystemName: "star")
        let session = DailySession(day: .now)
        let stat = StatEntry(day: .now)
        context.insert(badge)
        context.insert(session)
        context.insert(stat)
        try context.save()

        try DataReset.wipe(context: context)

        let badges = try context.fetch(FetchDescriptor<Badge>())
        let sessions = try context.fetch(FetchDescriptor<DailySession>())
        let stats = try context.fetch(FetchDescriptor<StatEntry>())
        XCTAssertTrue(badges.isEmpty)
        XCTAssertTrue(sessions.isEmpty)
        XCTAssertTrue(stats.isEmpty)
    }

    func test_wipe_onEmptyContext_doesNotThrow() throws {
        let context = container.mainContext
        // No insertions — should be safe
        XCTAssertNoThrow(try DataReset.wipe(context: context))
    }
}
