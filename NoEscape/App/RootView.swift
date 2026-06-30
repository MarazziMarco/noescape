import SwiftUI

/// Temporary root. S1 replaces this with onboarding/home routing.
struct RootView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "lock.shield")
                .font(.system(size: 56))
                .foregroundStyle(.tint)
            Text("NoEscape")
                .font(.largeTitle.bold())
            Text("Scaffold ready")
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

#Preview {
    RootView()
}
