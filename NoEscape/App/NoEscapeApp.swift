import SwiftUI
import SwiftData

@main
struct NoEscapeApp: App {
    @State private var appEnv = AppEnvironment(context: ModelContainer.noEscape.mainContext)

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(appEnv)
        }
        .modelContainer(.noEscape)
    }
}
