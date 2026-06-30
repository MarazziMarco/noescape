import SwiftUI
import SwiftData

@main
struct NoEscapeApp: App {
    var body: some Scene {
        WindowGroup {
            RootView()
        }
        .modelContainer(.noEscape)
    }
}
