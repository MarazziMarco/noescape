import Foundation
import SwiftData

@Model
final class Badge {
    @Attribute(.unique) var key: String
    var title: String
    var detail: String
    var iconSystemName: String
    var unlockedAt: Date?

    init(
        key: String,
        title: String,
        detail: String,
        iconSystemName: String,
        unlockedAt: Date? = nil
    ) {
        self.key = key
        self.title = title
        self.detail = detail
        self.iconSystemName = iconSystemName
        self.unlockedAt = unlockedAt
    }

    var isUnlocked: Bool { unlockedAt != nil }
}
