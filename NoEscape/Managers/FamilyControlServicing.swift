import Foundation
import FamilyControls

@MainActor
protocol FamilyControlServicing {
    var isAuthorized: Bool { get }
    func requestAuthorization() async throws
    func save(_ selection: FamilyActivitySelection)
    func currentSelection() -> FamilyActivitySelection
}
