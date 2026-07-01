import XCTest
import FamilyControls
@testable import NoEscape

final class SelectionStoreTests: XCTestCase {
    private var defaults: UserDefaults!
    private var store: SelectionStore!

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: "test.\(UUID().uuidString)")
        store = SelectionStore(defaults: defaults)
    }

    func test_emptySelection_byDefault() {
        XCTAssertTrue(store.selection.applicationTokens.isEmpty)
        XCTAssertFalse(store.shouldBlock)
    }

    func test_savingSelection_roundTrips() {
        var selection = FamilyActivitySelection()
        // Tokens cannot be synthesized in tests; verify an empty selection
        // survives an encode/decode round trip and the flag persists.
        store.selection = selection
        store.shouldBlock = true

        let reloaded = SelectionStore(defaults: defaults)
        XCTAssertEqual(reloaded.selection.applicationTokens, selection.applicationTokens)
        XCTAssertTrue(reloaded.shouldBlock)
        selection = reloaded.selection
        XCTAssertNotNil(selection)
    }
}
