import Foundation
import FamilyControls

/// Reads/writes the user's app selection and block flag to App-Group storage.
/// Shared by the app and the DeviceActivityMonitor extension.
struct SelectionStore {
    private let defaults: UserDefaults

    init(defaults: UserDefaults = AppGroup.defaults) {
        self.defaults = defaults
    }

    var selection: FamilyActivitySelection {
        get {
            guard let data = defaults.data(forKey: AppGroup.Keys.selection),
                  let decoded = try? JSONDecoder().decode(FamilyActivitySelection.self, from: data)
            else { return FamilyActivitySelection() }
            return decoded
        }
        nonmutating set {
            let data = try? JSONEncoder().encode(newValue)
            defaults.set(data, forKey: AppGroup.Keys.selection)
        }
    }

    var shouldBlock: Bool {
        get { defaults.bool(forKey: AppGroup.Keys.shouldBlock) }
        nonmutating set { defaults.set(newValue, forKey: AppGroup.Keys.shouldBlock) }
    }
}
