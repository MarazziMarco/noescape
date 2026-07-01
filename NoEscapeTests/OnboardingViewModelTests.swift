import XCTest
import FamilyControls
@testable import NoEscape

// MARK: - Fake Family Controls

@MainActor
final class FakeFamilyControlService: FamilyControlServicing {
    var isAuthorized: Bool = false
    var shouldThrow: Bool = false
    private(set) var savedSelection: FamilyActivitySelection?
    private(set) var authorizationRequested: Bool = false

    func requestAuthorization() async throws {
        authorizationRequested = true
        if shouldThrow {
            throw NSError(domain: "FakeError", code: 1, userInfo: [NSLocalizedDescriptionKey: "Simulator not supported"])
        }
        isAuthorized = true
    }

    func save(_ selection: FamilyActivitySelection) {
        savedSelection = selection
    }

    func currentSelection() -> FamilyActivitySelection {
        FamilyActivitySelection()
    }
}

// MARK: - Fake Notification Service

@MainActor
final class FakeNotificationService: NotificationServicing, @unchecked Sendable {
    var grantResult: Bool = true
    private(set) var authorizationRequested: Bool = false
    private(set) var remindersScheduled: Bool = false
    private(set) var cancelCalled: Bool = false

    func requestAuthorization() async -> Bool {
        authorizationRequested = true
        return grantResult
    }

    func scheduleDailyReminders() async {
        remindersScheduled = true
    }

    func cancelAll() async {
        cancelCalled = true
    }
}

// MARK: - Tests

@MainActor
final class OnboardingViewModelTests: XCTestCase {

    private func makeViewModel(
        familyControls: FakeFamilyControlService = FakeFamilyControlService(),
        notifications: FakeNotificationService = FakeNotificationService()
    ) -> OnboardingViewModel {
        OnboardingViewModel(familyControls: familyControls, notifications: notifications)
    }

    // MARK: - Initial state

    func test_initialStep_isWelcome() {
        let vm = makeViewModel()
        XCTAssertEqual(vm.currentStep, .welcome)
    }

    func test_initialFlags_areFalse() {
        let vm = makeViewModel()
        XCTAssertFalse(vm.isRequesting)
        XCTAssertFalse(vm.authFailed)
        XCTAssertFalse(vm.notificationsGranted)
    }

    // MARK: - advance() step order

    func test_advance_fromWelcome_goesFamilyControls() {
        let vm = makeViewModel()
        vm.advance()
        XCTAssertEqual(vm.currentStep, .familyControls)
    }

    func test_advance_fromFamilyControls_goesNotifications() {
        let vm = makeViewModel()
        vm.advance() // welcome -> familyControls
        vm.advance() // familyControls -> notifications
        XCTAssertEqual(vm.currentStep, .notifications)
    }

    func test_advance_fromNotifications_goesAppPicker() {
        let vm = makeViewModel()
        vm.advance() // welcome
        vm.advance() // familyControls
        vm.advance() // notifications
        XCTAssertEqual(vm.currentStep, .appPicker)
    }

    func test_advance_fromAppPicker_goesDone() {
        let vm = makeViewModel()
        vm.advance() // welcome
        vm.advance() // familyControls
        vm.advance() // notifications
        vm.advance() // appPicker -> done
        XCTAssertEqual(vm.currentStep, .done)
    }

    func test_advance_fromDone_staysDone() {
        let vm = makeViewModel()
        vm.advance() // welcome
        vm.advance() // familyControls
        vm.advance() // notifications
        vm.advance() // appPicker
        vm.advance() // done -> still done
        XCTAssertEqual(vm.currentStep, .done)
    }

    // MARK: - requestFamilyControls()

    func test_requestFamilyControls_onSuccess_advancesToNotifications() async {
        let fc = FakeFamilyControlService()
        fc.shouldThrow = false
        let vm = makeViewModel(familyControls: fc)
        vm.advance() // welcome -> familyControls
        await vm.requestFamilyControls()
        XCTAssertEqual(vm.currentStep, .notifications)
        XCTAssertFalse(vm.authFailed)
    }

    func test_requestFamilyControls_onFailure_setsAuthFailed_andStaysOnFamilyControls() async {
        let fc = FakeFamilyControlService()
        fc.shouldThrow = true
        let vm = makeViewModel(familyControls: fc)
        vm.advance() // welcome -> familyControls
        await vm.requestFamilyControls()
        XCTAssertTrue(vm.authFailed)
        XCTAssertEqual(vm.currentStep, .familyControls)
    }

    func test_requestFamilyControls_clearsAuthFailedBeforeRetry() async {
        let fc = FakeFamilyControlService()
        fc.shouldThrow = true
        let vm = makeViewModel(familyControls: fc)
        vm.advance()
        await vm.requestFamilyControls()
        XCTAssertTrue(vm.authFailed)

        // Now let it succeed
        fc.shouldThrow = false
        await vm.requestFamilyControls()
        XCTAssertFalse(vm.authFailed)
        XCTAssertEqual(vm.currentStep, .notifications)
    }

    func test_requestFamilyControls_callsService() async {
        let fc = FakeFamilyControlService()
        let vm = makeViewModel(familyControls: fc)
        vm.advance()
        await vm.requestFamilyControls()
        XCTAssertTrue(fc.authorizationRequested)
    }

    func test_requestFamilyControls_isRequestingFalseAfterCompletion() async {
        let fc = FakeFamilyControlService()
        let vm = makeViewModel(familyControls: fc)
        vm.advance()
        await vm.requestFamilyControls()
        XCTAssertFalse(vm.isRequesting)
    }

    // MARK: - skipFamilyControls()

    func test_skipFamilyControls_advancesAndClearsAuthFailed() async {
        let fc = FakeFamilyControlService()
        fc.shouldThrow = true
        let vm = makeViewModel(familyControls: fc)
        vm.advance() // welcome -> familyControls
        await vm.requestFamilyControls() // sets authFailed
        XCTAssertTrue(vm.authFailed)

        vm.skipFamilyControls()
        XCTAssertFalse(vm.authFailed)
        XCTAssertEqual(vm.currentStep, .notifications)
    }

    // MARK: - requestNotifications()

    func test_requestNotifications_whenGranted_setsGrantedTrue_andAdvances() async {
        let notif = FakeNotificationService()
        notif.grantResult = true
        let vm = makeViewModel(notifications: notif)
        vm.advance() // welcome
        vm.advance() // familyControls
        // now on notifications
        await vm.requestNotifications()
        XCTAssertTrue(vm.notificationsGranted)
        XCTAssertEqual(vm.currentStep, .appPicker)
    }

    func test_requestNotifications_whenDenied_setsGrantedFalse_andAdvances() async {
        let notif = FakeNotificationService()
        notif.grantResult = false
        let vm = makeViewModel(notifications: notif)
        vm.advance() // welcome
        vm.advance() // familyControls
        await vm.requestNotifications()
        XCTAssertFalse(vm.notificationsGranted)
        XCTAssertEqual(vm.currentStep, .appPicker)
    }

    func test_requestNotifications_callsService() async {
        let notif = FakeNotificationService()
        let vm = makeViewModel(notifications: notif)
        vm.advance()
        vm.advance()
        await vm.requestNotifications()
        XCTAssertTrue(notif.authorizationRequested)
    }

    func test_requestNotifications_isRequestingFalseAfterCompletion() async {
        let vm = makeViewModel()
        vm.advance()
        vm.advance()
        await vm.requestNotifications()
        XCTAssertFalse(vm.isRequesting)
    }

    // MARK: - saveSelection()

    func test_saveSelection_callsFamilyControlsSave() {
        let fc = FakeFamilyControlService()
        let vm = makeViewModel(familyControls: fc)
        vm.saveSelection()
        XCTAssertNotNil(fc.savedSelection)
    }

    func test_advance_fromAppPicker_savesThenDone() {
        let fc = FakeFamilyControlService()
        let vm = makeViewModel(familyControls: fc)
        vm.advance() // welcome
        vm.advance() // familyControls
        vm.advance() // notifications
        // now on appPicker
        vm.advance() // saves and goes done
        XCTAssertNotNil(fc.savedSelection)
        XCTAssertEqual(vm.currentStep, .done)
    }
}
