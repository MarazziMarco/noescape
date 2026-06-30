import Foundation

/// Constants shared between the app and the DeviceActivityMonitor extension.
enum AppGroup {
    static let identifier = "group.com.marco.noescape"

    /// UserDefaults suite backed by the App Group container.
    static var defaults: UserDefaults {
        guard let suite = UserDefaults(suiteName: identifier) else {
            fatalError("Missing App Group entitlement for \(identifier)")
        }
        return suite
    }

    enum Keys {
        /// Codable FamilyActivitySelection chosen by the user.
        static let selection = "selection.familyActivity"
        /// Whether restrictions should currently be applied.
        static let shouldBlock = "restriction.shouldBlock"
    }

    /// Fixed ManagedSettingsStore name used by both app and extension.
    static let managedStoreName = "NoEscapeStore"
}
