import Foundation
import ManagedSettings
import FamilyControls

@MainActor
struct RestrictionManager: RestrictionManaging {
    private let store: ManagedSettingsStore
    private let selectionStore: SelectionStore

    init(selectionStore: SelectionStore = SelectionStore()) {
        self.store = ManagedSettingsStore(named: .init(rawValue: AppGroup.managedStoreName))
        self.selectionStore = selectionStore
    }

    func apply() {
        let selection = selectionStore.selection
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty
            ? nil
            : .specific(selection.categoryTokens)
        selectionStore.shouldBlock = true
    }

    func clear() {
        store.clearAllSettings()
        selectionStore.shouldBlock = false
    }

    func sync(hasIncompleteTasks: Bool) {
        hasIncompleteTasks ? apply() : clear()
    }
}
