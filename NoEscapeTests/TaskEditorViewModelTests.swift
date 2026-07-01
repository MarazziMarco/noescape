import XCTest
@testable import NoEscape

// MARK: - Tests

@MainActor
final class TaskEditorViewModelTests: XCTestCase {

    // MARK: - Helpers

    private func makeViewModel(service: FakeTaskService = FakeTaskService()) -> TaskEditorViewModel {
        TaskEditorViewModel(tasks: service)
    }

    /// Builds a Date with specific calendar components in the current calendar.
    private func makeDate(year: Int, month: Int, day: Int, hour: Int, minute: Int) -> Date {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        comps.hour = hour
        comps.minute = minute
        comps.second = 0
        return Calendar.current.date(from: comps)!
    }

    // MARK: - canSave

    func test_canSave_falseWhenTitleIsEmpty() {
        let vm = makeViewModel()
        vm.title = ""
        XCTAssertFalse(vm.canSave)
    }

    func test_canSave_falseWhenTitleIsWhitespaceOnly() {
        let vm = makeViewModel()
        vm.title = "   \t\n "
        XCTAssertFalse(vm.canSave)
    }

    func test_canSave_trueWhenTitleHasNonWhitespace() {
        let vm = makeViewModel()
        vm.title = "  Buy milk  "
        XCTAssertTrue(vm.canSave)
    }

    func test_canSave_trueWhenTitleIsNonEmpty() {
        let vm = makeViewModel()
        vm.title = "Exercise"
        XCTAssertTrue(vm.canSave)
    }

    // MARK: - combinedDueDate

    func test_combinedDueDate_mergesDateAndTime() {
        let vm = makeViewModel()
        // Set the date component to 2025-03-15
        vm.date = makeDate(year: 2025, month: 3, day: 15, hour: 0, minute: 0)
        // Set the time component to 14:30
        vm.time = makeDate(year: 2000, month: 1, day: 1, hour: 14, minute: 30)

        let result = vm.combinedDueDate()
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: result)

        XCTAssertEqual(comps.year, 2025)
        XCTAssertEqual(comps.month, 3)
        XCTAssertEqual(comps.day, 15)
        XCTAssertEqual(comps.hour, 14)
        XCTAssertEqual(comps.minute, 30)
    }

    func test_combinedDueDate_usesDateForYearMonthDay() {
        let vm = makeViewModel()
        vm.date = makeDate(year: 2026, month: 12, day: 31, hour: 0, minute: 0)
        vm.time = makeDate(year: 2000, month: 6, day: 1, hour: 9, minute: 5)

        let result = vm.combinedDueDate()
        let cal = Calendar.current
        let comps = cal.dateComponents([.year, .month, .day, .hour, .minute], from: result)

        XCTAssertEqual(comps.year, 2026)
        XCTAssertEqual(comps.month, 12)
        XCTAssertEqual(comps.day, 31)
        XCTAssertEqual(comps.hour, 9)
        XCTAssertEqual(comps.minute, 5)
    }

    // MARK: - save()

    func test_save_callsAddOnce() throws {
        let service = FakeTaskService()
        let vm = makeViewModel(service: service)
        vm.title = "Read a book"
        vm.priority = .high
        vm.category = .study

        try vm.save()

        XCTAssertEqual(service.storedTasks.count, 1)
    }

    func test_save_persistsExpectedTitle() throws {
        let service = FakeTaskService()
        let vm = makeViewModel(service: service)
        vm.title = "  Morning Run  "

        try vm.save()

        XCTAssertEqual(service.storedTasks.first?.title, "Morning Run")
    }

    func test_save_persistsExpectedPriority() throws {
        let service = FakeTaskService()
        let vm = makeViewModel(service: service)
        vm.title = "Sprint"
        vm.priority = .high

        try vm.save()

        XCTAssertEqual(service.storedTasks.first?.priority, .high)
    }

    func test_save_persistsExpectedCategory() throws {
        let service = FakeTaskService()
        let vm = makeViewModel(service: service)
        vm.title = "Leg day"
        vm.category = .fitness

        try vm.save()

        XCTAssertEqual(service.storedTasks.first?.category, .fitness)
    }

    func test_save_detailIsNilWhenNotesIsEmpty() throws {
        let service = FakeTaskService()
        let vm = makeViewModel(service: service)
        vm.title = "Empty notes"
        vm.notes = ""

        try vm.save()

        XCTAssertNil(service.storedTasks.first?.detail)
    }

    func test_save_detailIsNilWhenNotesIsWhitespaceOnly() throws {
        let service = FakeTaskService()
        let vm = makeViewModel(service: service)
        vm.title = "Whitespace notes"
        vm.notes = "   "

        try vm.save()

        XCTAssertNil(service.storedTasks.first?.detail)
    }

    func test_save_detailIsSetWhenNotesHasContent() throws {
        let service = FakeTaskService()
        let vm = makeViewModel(service: service)
        vm.title = "Study Swift"
        vm.notes = "  Focus on concurrency  "

        try vm.save()

        XCTAssertEqual(service.storedTasks.first?.detail, "Focus on concurrency")
    }

    func test_save_throwsWhenServiceThrows() {
        let service = FakeTaskService()
        service.shouldThrow = true
        let vm = makeViewModel(service: service)
        vm.title = "Will fail"

        XCTAssertThrowsError(try vm.save())
    }
}
