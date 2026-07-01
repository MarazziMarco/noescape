import SwiftUI
import SwiftData
import FamilyControls

struct OnboardingView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var viewModel: OnboardingViewModel?
    let onComplete: () -> Void

    var body: some View {
        ZStack {
            // Always-present background so the container is never empty:
            // an empty container would not fire .onAppear and the view model
            // would never be created, leaving the screen blank.
            Color(uiColor: .systemBackground)
                .ignoresSafeArea()

            if let vm = viewModel {
                stepView(vm: vm)
                    .transition(.asymmetric(
                        insertion: .move(edge: .trailing).combined(with: .opacity),
                        removal: .move(edge: .leading).combined(with: .opacity)
                    ))
                    .animation(.spring(response: 0.4, dampingFraction: 0.85), value: vm.currentStep)
                    .onChange(of: vm.currentStep) { _, newStep in
                        if newStep == .done {
                            Haptics.success()
                            onComplete()
                        }
                    }
            }
        }
        .onAppear {
            if viewModel == nil {
                viewModel = OnboardingViewModel(
                    familyControls: env.familyControls,
                    notifications: env.notifications
                )
            }
        }
    }

    // MARK: - Step Router

    @ViewBuilder
    private func stepView(vm: OnboardingViewModel) -> some View {
        switch vm.currentStep {
        case .welcome:
            welcomeStep(vm: vm)
        case .familyControls:
            familyControlsStep(vm: vm)
        case .notifications:
            notificationsStep(vm: vm)
        case .appPicker:
            appPickerStep(vm: vm)
        case .done:
            // Handled via onChange — show a brief loading state
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }

    // MARK: - Step 1: Welcome

    private func welcomeStep(vm: OnboardingViewModel) -> some View {
        OnboardingPage(
            systemImage: "lock.shield.fill",
            imageColor: .accentColor,
            title: "NoEscape",
            body: "Questa app blocca le tue app distraenti finché non completi le attività importanti.",
            primaryAction: {
                OnboardingPrimaryButton(title: "Continua") {
                    Haptics.tap()
                    vm.advance()
                }
            }
        )
    }

    // MARK: - Step 2: Family Controls

    private func familyControlsStep(vm: OnboardingViewModel) -> some View {
        OnboardingPage(
            systemImage: "person.2.shield.fill",
            imageColor: .blue,
            title: "Controllo Accesso",
            body: "NoEscape usa Family Controls per bloccare le app. Questo richiede il tuo permesso.",
            primaryAction: {
                OnboardingPrimaryButton(
                    title: "Concedi accesso",
                    isLoading: vm.isRequesting
                ) {
                    Haptics.tap()
                    Task { await vm.requestFamilyControls() }
                }
            },
            secondaryAction: {
                if vm.authFailed {
                    VStack(spacing: 8) {
                        Text("Family Controls funziona solo su iPhone reale")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .multilineTextAlignment(.center)
                        OnboardingSecondaryButton(title: "Continua comunque") {
                            Haptics.tap()
                            vm.skipFamilyControls()
                        }
                    }
                }
            }
        )
    }

    // MARK: - Step 3: Notifications

    private func notificationsStep(vm: OnboardingViewModel) -> some View {
        OnboardingPage(
            systemImage: "bell.badge.fill",
            imageColor: .orange,
            title: "Notifiche",
            body: "Ricevi promemoria giornalieri per completare le tue attività e mantenerti on track.",
            primaryAction: {
                OnboardingPrimaryButton(
                    title: "Attiva notifiche",
                    isLoading: vm.isRequesting
                ) {
                    Haptics.tap()
                    Task { await vm.requestNotifications() }
                }
            },
            secondaryAction: {
                OnboardingSecondaryButton(title: "Non adesso") {
                    Haptics.tap()
                    vm.advance()
                }
            }
        )
    }

    // MARK: - Step 4: App Picker

    private func appPickerStep(vm: OnboardingViewModel) -> some View {
        @Bindable var vm = vm
        return VStack(spacing: 0) {
            VStack(spacing: 8) {
                Image(systemName: "apps.iphone.badge.plus")
                    .font(.system(size: 52, weight: .semibold))
                    .foregroundStyle(.purple)
                    .padding(.top, 56)
                    .accessibilityHidden(true)

                Text("Scegli le App")
                    .font(.largeTitle.bold())
                    .padding(.top, 16)

                Text("Seleziona le app che vuoi bloccare durante le attività.")
                    .font(.body)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
                    .padding(.top, 8)
            }

            FamilyActivityPicker(selection: $vm.selection)
                .frame(maxHeight: .infinity)
                .padding(.top, 16)

            VStack(spacing: 12) {
                OnboardingPrimaryButton(title: "Continua") {
                    Haptics.tap()
                    vm.advance()
                }

                if vm.selection.applicationTokens.isEmpty &&
                   vm.selection.categoryTokens.isEmpty &&
                   vm.selection.webDomainTokens.isEmpty {
                    OnboardingSecondaryButton(title: "Salta per ora") {
                        Haptics.tap()
                        vm.advance()
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: .systemBackground))
    }
}

#Preview {
    OnboardingView(onComplete: {})
        .environment(AppEnvironment(context: try! ModelContainer(
            for: TaskItem.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        ).mainContext))
}
