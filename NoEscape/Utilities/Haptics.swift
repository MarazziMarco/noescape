import UIKit

/// Thin wrapper around UIKit feedback generators.
/// All methods are `@MainActor` because UIKit feedback generators must run on the main thread.
@MainActor
enum Haptics {
    /// Notification-style success feedback (e.g. task completed).
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    /// Notification-style error feedback.
    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.error)
    }

    /// Light impact (e.g. tapping a button or checkbox).
    static func tap() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Medium impact.
    static func impact() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }
}
