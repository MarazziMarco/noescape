import SwiftUI

/// Reusable full-screen page layout used by each onboarding step.
struct OnboardingPage<PrimaryAction: View, SecondaryAction: View>: View {
    let systemImage: String
    let imageColor: Color
    let title: String
    let description: String
    @ViewBuilder var primaryAction: () -> PrimaryAction
    @ViewBuilder var secondaryAction: () -> SecondaryAction

    init(
        systemImage: String,
        imageColor: Color = .accentColor,
        title: String,
        body: String,
        @ViewBuilder primaryAction: @escaping () -> PrimaryAction,
        @ViewBuilder secondaryAction: @escaping () -> SecondaryAction = { EmptyView() }
    ) {
        self.systemImage = systemImage
        self.imageColor = imageColor
        self.title = title
        self.description = body
        self.primaryAction = primaryAction
        self.secondaryAction = secondaryAction
    }

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Icon
            Image(systemName: systemImage)
                .font(.system(size: 80, weight: .semibold))
                .foregroundStyle(imageColor)
                .padding(.bottom, 32)
                .accessibilityHidden(true)

            // Title
            Text(title)
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
                .foregroundStyle(.primary)
                .padding(.horizontal, 24)
                .padding(.bottom, 16)

            // Body
            Text(description)
                .font(.body)
                .multilineTextAlignment(.center)
                .foregroundStyle(.secondary)
                .padding(.horizontal, 32)
                .fixedSize(horizontal: false, vertical: true)

            Spacer()
            Spacer()

            // Actions
            VStack(spacing: 12) {
                primaryAction()
                secondaryAction()
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemBackground))
    }
}

// MARK: - Primary Button Style

struct OnboardingPrimaryButton: View {
    let title: String
    let isLoading: Bool
    let action: () -> Void

    init(title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Group {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    Text(title)
                        .font(.headline)
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 52)
        }
        .buttonStyle(.borderedProminent)
        .buttonBorderShape(.roundedRectangle(radius: 14))
        .controlSize(.large)
        .disabled(isLoading)
    }
}

// MARK: - Secondary Button Style

struct OnboardingSecondaryButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }
}
