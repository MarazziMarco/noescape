import XCTest
@testable import NoEscape

// MARK: - Fake Service

@MainActor
final class FakeTaskService: TaskServicing {
    var storedTasks: [TaskItem] = []
    var shouldThrow = false

    func todaysTasks() throws -> [TaskItem] {
        if shouldThrow { throw NSError(domain: "FakeError", code: 1) }
        return storedTasks
    }

    func incompleteCount() throws -> Int {
        try todaysTasks().filter { !$0.isDone }.count
    }

    func add(_ task: TaskItem) throws {
        if shouldThrow { throw NSError(domain: "FakeError", code: 1) }
        storedTasks.append(task)
    }

    func delete(_ task: TaskItem) throws {
        if shouldThrow { throw NSError(domain: "FakeError", code: 1) }
        storedTasks.removeAll { $0.id == task.id }
    }

    func setDone(_ task: TaskItem, done: Bool) throws {
        if shouldThrow { throw NSError(domain: "FakeError", code: 1) }
        task.isDone = done
        task.completedAt = done ? .now : nil
    }
}

// MARK: - Tests

@MainActor
final class HomeViewModelTests: XCTestCase {

    private func makeTask(title: String, isDone: Bool = false) -> TaskItem {
        TaskItem(
            title: title,
            priority: .medium,
            category: .work,
            dueDate: .now,
            isDone: isDone
        )
    }

    // MARK: Initial state

    func test_initialState_isEmpty() {
        let service = FakeTaskService()
        let vm = HomeViewModel(service: service)
        XCTAssertEqual(vm.tasks.count, 0)
        XCTAssertEqual(vm.completedCount, 0)
        XCTAssertEqual(vm.totalCount, 0)
        XCTAssertEqual(vm.progress, 0.0)
    }

    // MARK: load()

    func test_load_populatesTasks() async throws {
        let service = FakeTaskService()
        service.storedTasks = [makeTask(title: "A"), makeTask(title: "B", isDone: true)]
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertEqual(vm.tasks.count, 2)
    }

    func test_load_setsErrorMessageOnFailure() {
        let service = FakeTaskService()
        service.shouldThrow = true
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertNotNil(vm.errorMessage)
    }

    // MARK: Computed properties

    func test_completedCount_countsOnlyDone() {
        let service = FakeTaskService()
        service.storedTasks = [
            makeTask(title: "Done", isDone: true),
            makeTask(title: "Not Done"),
            makeTask(title: "Also Done", isDone: true)
        ]
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertEqual(vm.completedCount, 2)
        XCTAssertEqual(vm.totalCount, 3)
    }

    func test_progress_isCorrectFraction() {
        let service = FakeTaskService()
        service.storedTasks = [
            makeTask(title: "Done", isDone: true),
            makeTask(title: "Not Done")
        ]
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertEqual(vm.progress, 0.5, accuracy: 0.001)
    }

    func test_progress_isZeroWhenNoTasks() {
        let service = FakeTaskService()
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertEqual(vm.progress, 0.0)
    }

    func test_progress_isOneWhenAllDone() {
        let service = FakeTaskService()
        service.storedTasks = [
            makeTask(title: "A", isDone: true),
            makeTask(title: "B", isDone: true)
        ]
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertEqual(vm.progress, 1.0, accuracy: 0.001)
    }

    // MARK: toggle()

    func test_toggle_marksTaskDone() {
        let service = FakeTaskService()
        let task = makeTask(title: "Pending")
        service.storedTasks = [task]
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertFalse(vm.tasks[0].isDone)

        vm.toggle(vm.tasks[0])
        XCTAssertTrue(vm.tasks[0].isDone)
        XCTAssertEqual(vm.completedCount, 1)
    }

    func test_toggle_marksTaskUndone() {
        let service = FakeTaskService()
        let task = makeTask(title: "Completed", isDone: true)
        service.storedTasks = [task]
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertTrue(vm.tasks[0].isDone)

        vm.toggle(vm.tasks[0])
        XCTAssertFalse(vm.tasks[0].isDone)
        XCTAssertEqual(vm.completedCount, 0)
    }

    func test_toggle_updatesProgress() {
        let service = FakeTaskService()
        let taskA = makeTask(title: "A")
        let taskB = makeTask(title: "B")
        service.storedTasks = [taskA, taskB]
        let vm = HomeViewModel(service: service)
        vm.load()
        XCTAssertEqual(vm.progress, 0.0)

        vm.toggle(vm.tasks[0])
        XCTAssertEqual(vm.progress, 0.5, accuracy: 0.001)
    }

    func test_toggle_setsErrorOnFailure() {
        let service = FakeTaskService()
        let task = makeTask(title: "Task")
        service.storedTasks = [task]
        let vm = HomeViewModel(service: service)
        vm.load()

        service.shouldThrow = true
        vm.toggle(vm.tasks[0])
        XCTAssertNotNil(vm.errorMessage)
    }
}
