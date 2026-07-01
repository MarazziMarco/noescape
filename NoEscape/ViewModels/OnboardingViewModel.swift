import Foundation
import FamilyControls

// MARK: - Step

enum OnboardingStep: Equatable {
    case welcome
    case familyControls
    case notifications
    case appPicker
    case done
}

// MARK: - ViewModel

@MainActor
@Observable
final class OnboardingViewModel {

    // MARK: - State

    private(set) var currentStep: OnboardingStep = .welcome
    var selection: FamilyActivitySelection = FamilyActivitySelection()
    private(set) var isRequesting: Bool = false
    private(set) var authFailed: Bool = false
    private(set) var notificationsGranted: Bool = false

    // MARK: - Dependencies

    private let familyControls: FamilyControlServicing
    private let notifications: NotificationServicing

    // MARK: - Init

    init(familyControls: FamilyControlServicing, notifications: NotificationServicing) {
        self.familyControls = familyControls
        self.notifications = notifications
    }

    // MARK: - Navigation

    func advance() {
        switch currentStep {
        case .welcome:
            currentStep = .familyControls
        case .familyControls:
            currentStep = .notifications
        case .notifications:
            currentStep = .appPicker
        case .appPicker:
            saveSelection()
            currentStep = .done
        case .done:
            break
        }
    }

    // MARK: - Family Controls

    func requestFamilyControls() async {
        authFailed = false
        isRequesting = true
        defer { isRequesting = false }
        do {
            try await familyControls.requestAuthorization()
            advance()
        } catch {
            authFailed = true
            // Do NOT advance automatically — the view will show a "Continua comunque" button.
        }
    }

    func skipFamilyControls() {
        authFailed = false
        advance()
    }

    // MARK: - Notifications

    func requestNotifications() async {
        isRequesting = true
        defer { isRequesting = false }
        let granted = await notifications.requestAuthorization()
        notificationsGranted = granted
        advance()
    }

    // MARK: - App Picker

    func saveSelection() {
        familyControls.save(selection)
    }
}
