import Foundation

@MainActor
@Observable
final class FocusViewModel {
    // MARK: - Published state

    private(set) var tasks: [TaskItem] = []
    var errorMessage: String?

    // MARK: - Dependencies

    private let service: TaskServicing
    private let restrictions: RestrictionManaging

    // MARK: - Init

    init(service: TaskServicing, restrictions: RestrictionManaging) {
        self.service = service
        self.restrictions = restrictions
    }

    // MARK: - Computed

    var remainingTasks: [TaskItem] {
        tasks.filter { !$0.isDone }
    }

    var completedCount: Int {
        tasks.filter(\.isDone).count
    }

    var totalCount: Int {
        tasks.count
    }

    var progress: Double {
        guard totalCount > 0 else { return 0 }
        return Double(completedCount) / Double(totalCount)
    }

    var allDone: Bool {
        totalCount > 0 && remainingTasks.isEmpty
    }

    // MARK: - Actions

    func load() {
        do {
            tasks = try service.todaysTasks()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        syncRestrictions()
    }

    func toggle(_ task: TaskItem) {
        do {
            try service.setDone(task, done: !task.isDone)
            tasks = (try? service.todaysTasks()) ?? tasks
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
        syncRestrictions()
    }

    // MARK: - Private helpers

    private func syncRestrictions() {
        let hasIncomplete = tasks.contains { !$0.isDone }
        restrictions.sync(hasIncompleteTasks: hasIncomplete)
    }
}
