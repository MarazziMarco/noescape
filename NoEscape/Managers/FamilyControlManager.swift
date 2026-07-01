import Foundation
import FamilyControls

@MainActor
struct FamilyControlManager: FamilyControlServicing {
    private let selectionStore: SelectionStore

    init(selectionStore: SelectionStore = SelectionStore()) {
        self.selectionStore = selectionStore
    }

    var isAuthorized: Bool {
        AuthorizationCenter.shared.authorizationStatus == .approved
    }

    func requestAuthorization() async throws {
        try await AuthorizationCenter.shared.requestAuthorization(for: .individual)
    }

    func save(_ selection: FamilyActivitySelection) {
        selectionStore.selection = selection
    }

    func currentSelection() -> FamilyActivitySelection {
        selectionStore.selection
    }
}
