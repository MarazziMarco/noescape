import SwiftUI
import SwiftData

struct FocusView: View {
    @Environment(AppEnvironment.self) private var env
    @Environment(\.dismiss) private var dismiss
    @State private var viewModel: FocusViewModel?

    var body: some View {
        Group {
            if let vm = viewModel {
                content(vm: vm)
            } else {
                ProgressView()
                    .onAppear { setupViewModel() }
            }
        }
    }

    // MARK: - Main content

    @ViewBuilder
    private func content(vm: FocusViewModel) -> some View {
        ZStack {
            // Background gradient
            LinearGradient(
                colors: [Color.black, Color(red: 0.08, green: 0.05, blue: 0.12)],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 28) {
                    // Hero section
                    heroSection(vm: vm)

                    // Progress section
                    progressSection(vm: vm)

                    // Task list or success state
                    if vm.allDone {
                        successState
                    } else if !vm.remainingTasks.isEmpty {
                        remainingTasksSection(vm: vm)
                    }

                    // Error banner
                    if let msg = vm.errorMessage {
                        Text(msg)
                            .font(.caption)
                            .foregroundStyle(.red)
                            .padding(.horizontal)
                    }

                    Spacer(minLength: 16)

                    // Bottom CTA
                    bottomButton(vm: vm)
                }
                .padding(.top, 24)
                .padding(.bottom, 40)
            }
        }
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.hidden, for: .navigationBar)
        .onAppear { vm.load() }
    }

    // MARK: - Hero section

    @ViewBuilder
    private func heroSection(vm: FocusViewModel) -> some View {
        VStack(spacing: 16) {
            // Flame icon
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.orange.opacity(0.3), Color.clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 60
                        )
                    )
                    .frame(width: 120, height: 120)

                Image(systemName: "flame.fill")
                    .font(.system(size: 60))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.yellow, .orange, .red],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .symbolEffect(.pulse, options: .repeating)
            }

            VStack(spacing: 6) {
                Text("Stay Focused")
                    .font(.largeTitle.bold())
                    .foregroundStyle(.white)

                Text("You still have important things to do.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Progress section

    @ViewBuilder
    private func progressSection(vm: FocusViewModel) -> some View {
        GlassCard {
            VStack(spacing: 16) {
                // Big percentage
                HStack(alignment: .lastTextBaseline, spacing: 2) {
                    Text("\(Int(vm.progress * 100))")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.accentColor, .purple],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .contentTransition(.numericText())
                        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: vm.progress)

                    Text("%")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(.secondary)
                }

                // Progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(.secondary.opacity(0.2))
                            .frame(height: 10)

                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.accentColor, .purple],
                                    startPoint: .leading,
                                    endPoint: .trailing
                                )
                            )
                            .frame(
                                width: max(0, geo.size.width * vm.progress),
                                height: 10
                            )
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: vm.progress)
                    }
                }
                .frame(height: 10)

                // Completed / total label
                HStack {
                    Text("\(vm.completedCount) of \(vm.totalCount) tasks completed")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(vm.remainingTasks.count) remaining")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(vm.remainingTasks.isEmpty ? .green : .orange)
                }
            }
        }
        .padding(.horizontal)
    }

    // MARK: - Remaining tasks

    @ViewBuilder
    private func remainingTasksSection(vm: FocusViewModel) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Still To Do")
                .font(.headline)
                .foregroundStyle(.white)
                .padding(.horizontal)

            LazyVStack(spacing: 0) {
                ForEach(vm.remainingTasks, id: \.id) { task in
                    TaskRowView(task: task) {
                        Haptics.tap()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            vm.toggle(task)
                        }
                        if !task.isDone {
                            Haptics.success()
                        }
                    }
                    .glassCard(cornerRadius: 14, padding: 12)
                    .padding(.horizontal)
                    .padding(.vertical, 3)
                }
            }
        }
    }

    // MARK: - Success state

    private var successState: some View {
        VStack(spacing: 20) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color.green.opacity(0.25), Color.clear],
                            center: .center,
                            startRadius: 20,
                            endRadius: 60
                        )
                    )
                    .frame(width: 120, height: 120)

                Image(systemName: "checkmark.seal.fill")
                    .font(.system(size: 64))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.green, .mint],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .symbolEffect(.bounce, options: .nonRepeating)
            }

            VStack(spacing: 8) {
                Text("All done!")
                    .font(.title.bold())
                    .foregroundStyle(.white)

                Text("Your apps are unlocked.")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }

    // MARK: - Bottom button

    @ViewBuilder
    private func bottomButton(vm: FocusViewModel) -> some View {
        Button {
            Haptics.tap()
            dismiss()
        } label: {
            HStack(spacing: 10) {
                if vm.allDone {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.body.weight(.semibold))
                    Text("Done")
                        .font(.body.weight(.semibold))
                } else {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.body.weight(.semibold))
                    Text("Continue Working")
                        .font(.body.weight(.semibold))
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                vm.allDone
                    ? LinearGradient(colors: [.green, .mint], startPoint: .leading, endPoint: .trailing)
                    : LinearGradient(colors: [.accentColor, .purple], startPoint: .leading, endPoint: .trailing)
            )
            .foregroundStyle(.white)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: (vm.allDone ? Color.green : Color.accentColor).opacity(0.4), radius: 12, x: 0, y: 6)
        }
        .padding(.horizontal)
        .animation(.spring(response: 0.4, dampingFraction: 0.7), value: vm.allDone)
    }

    // MARK: - Setup

    private func setupViewModel() {
        let vm = FocusViewModel(service: env.tasks, restrictions: env.restrictions)
        vm.load()
        viewModel = vm
    }
}

#Preview {
    NavigationStack {
        FocusView()
    }
    .environment(AppEnvironment(context: {
        let container = try! ModelContainer(
            for: ModelContainer.noEscapeSchema,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
        return container.mainContext
    }()))
}
