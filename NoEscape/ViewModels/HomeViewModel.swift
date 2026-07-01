import Foundation

@MainActor
@Observable
final class HomeViewModel {
    // MARK: - Published state

    private(set) var tasks: [TaskItem] = []
    var errorMessage: String?

    // MARK: - Dependencies

    private let service: TaskServicing

    // MARK: - Init

    init(service: TaskServicing) {
        self.service = service
    }

    // MARK: - Computed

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

    // MARK: - Actions

    func load() {
        do {
            tasks = try service.todaysTasks()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func toggle(_ task: TaskItem) {
        do {
            try service.setDone(task, done: !task.isDone)
            // Reload to reflect latest state from the service.
            tasks = (try? service.todaysTasks()) ?? tasks
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
