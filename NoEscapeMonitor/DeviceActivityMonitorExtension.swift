import DeviceActivity
import ManagedSettings
import FamilyControls

/// Principal class for the DeviceActivityMonitor extension.
/// Full re-block logic lands in S4; S0 provides a compiling skeleton.
final class DeviceActivityMonitorExtension: DeviceActivityMonitor {
    private let store = ManagedSettingsStore(named: .init(rawValue: AppGroup.managedStoreName))

    override func intervalDidStart(for activity: DeviceActivityName) {
        super.intervalDidStart(for: activity)
        // S4 fills this; SelectionStore wired in once it exists.
        // Re-apply restrictions from SelectionStore at the start of a new day.
    }

    override func intervalDidEnd(for activity: DeviceActivityName) {
        super.intervalDidEnd(for: activity)
    }
}
