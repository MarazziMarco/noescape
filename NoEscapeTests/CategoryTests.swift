import XCTest
import SwiftUI
@testable import NoEscape

final class CategoryTests: XCTestCase {
    func test_allCategories_haveDistinctSymbols() {
        let symbols = TaskCategory.allCases.map(\.symbolName)
        XCTAssertEqual(Set(symbols).count, TaskCategory.allCases.count)
    }

    func test_priority_isComparableByRank() {
        XCTAssertTrue(Priority.low.rank < Priority.high.rank)
        XCTAssertEqual(Priority.allCases.count, 3)
    }

    func test_everyCategory_hasNonEmptyTitle() {
        for category in TaskCategory.allCases {
            XCTAssertFalse(category.title.isEmpty)
        }
    }
}
