import XCTest
@testable import NoEscape

@MainActor
final class FocusViewModelTests: XCTestCase {

    private func makeTask(title: String, isDone: Bool = false) -> TaskItem {
        TaskItem(title: title, priority: .medium, category: .work, dueDate: .now, isDone: isDone)
    }

    private func makeVM(
        _ tasks: [TaskItem],
        restrictions: FakeRestrictionManager = FakeRestrictionManager()
    ) -> (FocusViewModel, FakeTaskService, FakeRestrictionManager) {
        let service = FakeTaskService()
        service.storedTasks = tasks
        let vm = FocusViewModel(service: service, restrictions: restrictions)
        return (vm, service, restrictions)
    }

    func test_remainingTasks_returnsOnlyIncomplete() {
        let (vm, _, _) = makeVM([
            makeTask(title: "a", isDone: true),
            makeTask(title: "b", isDone: false),
            makeTask(title: "c", isDone: false)
        ])
        vm.load()
        XCTAssertEqual(vm.remainingTasks.count, 2)
        XCTAssertEqual(vm.completedCount, 1)
        XCTAssertEqual(vm.totalCount, 3)
    }

    func test_progress_isFractionCompleted() {
        let (vm, _, _) = makeVM([
            makeTask(title: "a", isDone: true),
            makeTask(title: "b", isDone: false)
        ])
        vm.load()
        XCTAssertEqual(vm.progress, 0.5, accuracy: 0.0001)
    }

    func test_allDone_false_whenRemaining_true_whenComplete_false_whenEmpty() {
        let (vm1, _, _) = makeVM([makeTask(title: "a", isDone: false)])
        vm1.load()
        XCTAssertFalse(vm1.allDone)

        let (vm2, _, _) = makeVM([makeTask(title: "a", isDone: true)])
        vm2.load()
        XCTAssertTrue(vm2.allDone)

        let (vm3, _, _) = makeVM([])
        vm3.load()
        XCTAssertFalse(vm3.allDone)
    }

    func test_toggle_lastTask_unblocks_then_reblocks() {
        let task = makeTask(title: "a", isDone: false)
        let (vm, _, restrictions) = makeVM([task])
        vm.load()

        vm.toggle(task)      // now all done -> unblock
        XCTAssertEqual(restrictions.lastSyncValue, false)

        vm.toggle(task)      // back to incomplete -> block
        XCTAssertEqual(restrictions.lastSyncValue, true)
    }
}
