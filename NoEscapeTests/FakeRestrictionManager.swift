import Foundation
@testable import NoEscape

@MainActor
final class FakeRestrictionManager: RestrictionManaging {
    private(set) var applyCount = 0
    private(set) var clearCount = 0
    private(set) var lastSyncValue: Bool?

    func apply() {
        applyCount += 1
    }

    func clear() {
        clearCount += 1
    }

    func sync(hasIncompleteTasks: Bool) {
        lastSyncValue = hasIncompleteTasks
    }
}
