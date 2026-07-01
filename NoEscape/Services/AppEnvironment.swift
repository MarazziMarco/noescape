import SwiftData

/// Dependency container injected into the SwiftUI environment.
/// ViewModels receive their services from here (no hidden singletons).
@MainActor
@Observable
final class AppEnvironment {
    let tasks: TaskServicing
    let notifications: NotificationServicing
    let statistics: StatisticsServicing
    let gamification: GamificationServicing
    let restrictions: RestrictionManaging
    let familyControls: FamilyControlServicing
    let scheduler: DeviceActivityScheduling

    init(context: ModelContext) {
        self.tasks = TaskService(context: context)
        self.notifications = NotificationService()
        self.statistics = StatisticsService(context: context)
        self.gamification = GamificationService()
        self.restrictions = RestrictionManager()
        self.familyControls = FamilyControlManager()
        self.scheduler = DeviceActivityScheduler()
    }
}
