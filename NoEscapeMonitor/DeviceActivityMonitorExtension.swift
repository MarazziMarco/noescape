import DeviceActivity
import ManagedSettings
import FamilyControls

/// Principal class for the DeviceActivityMonitor extension.
/// Full re-block logic lands in S4; S0 provides a compiling skeleton.
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let store = ManagedSettingsStore(named: .init(rawValue: AppGroup.managedStoreName))

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        let selectionStore = SelectionStore()
        let selection = selectionStore.selection
        store.shield.applications = selection.applicationTokens.isEmpty ? nil : selection.applicationTokens
        store.shield.applicationCategories = selection.categoryTokens.isEmpty ? nil : .specific(selection.categoryTokens)
        selectionStore.shouldBlock = true
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
    }
}
