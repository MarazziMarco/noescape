import XCTest
import SwiftUI
@testable import NoEscape

final class AppThemeTests: XCTestCase {

    func test_allCasesCount_isThree() {
        XCTAssertEqual(AppTheme.allCases.count, 3)
    }

    func test_colorScheme_system_isNil() {
        XCTAssertNil(AppTheme.system.colorScheme)
    }

    func test_colorScheme_light_isLight() {
        XCTAssertEqual(AppTheme.light.colorScheme, .light)
    }

    func test_colorScheme_dark_isDark() {
        XCTAssertEqual(AppTheme.dark.colorScheme, .dark)
    }

    func test_titles_areNonEmpty() {
        for theme in AppTheme.allCases {
            XCTAssertFalse(theme.title.isEmpty, "\(theme.rawValue) has empty title")
        }
    }

    func test_rawValue_roundtrips() {
        for theme in AppTheme.allCases {
            XCTAssertEqual(AppTheme(rawValue: theme.rawValue), theme)
        }
    }
}
