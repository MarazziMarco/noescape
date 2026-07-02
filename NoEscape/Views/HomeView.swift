import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(AppEnvironment.self) private var env
    @State private var viewModel: HomeViewModel?
    @State private var showAddSheet = false
    @AppStorage("userName") private var userName = "Marco"

    // Greeting helpers
    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12: return "Good Morning"
        case 12..<17: return "Good Afternoon"
        default:      return "Good Evening"
        }
    }

    private var todayFormatted: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE d MMMM"
        return formatter.string(from: .now)
    }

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
    private func content(vm: HomeViewModel) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(greeting), \(userName)")
                        .font(.largeTitle.bold())
                        .foregroundStyle(.primary)
                    Text(todayFormatted)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.horizontal)
                .padding(.top, 8)

                // Progress card
                ProgressCard(
                    completed: vm.completedCount,
                    total: vm.totalCount,
                    progress: vm.progress
                )
                .padding(.horizontal)

                // Focus entry point — visible only when there are incomplete tasks
                if vm.tasks.contains(where: { !$0.isDone }) {
                    NavigationLink(destination: FocusView()) {
                        HStack(spacing: 10) {
                            Image(systemName: "flame.fill")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(
                                    LinearGradient(
                                        colors: [.yellow, .orange, .red],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            Text("Focus")
                                .font(.body.weight(.semibold))
                                .foregroundStyle(.primary)
                            Spacer()
                            Image(systemName: "chevron.right")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .strokeBorder(
                                    LinearGradient(
                                        colors: [.orange.opacity(0.6), .red.opacity(0.3)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    ),
                                    lineWidth: 1
                                )
                        )
                        .shadow(color: .orange.opacity(0.15), radius: 8, x: 0, y: 4)
                    }
                    .padding(.horizontal)
                }

                // Error banner (non-fatal)
                if let msg = vm.errorMessage {
                    Text(msg)
                        .font(.caption)
                        .foregroundStyle(.red)
                        .padding(.horizontal)
                }

                // Task list or empty state
                if vm.tasks.isEmpty {
                    emptyState
                } else {
                    taskList(vm: vm)
                }
            }
            .padding(.bottom, 32)
        }
        .navigationTitle("")
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                NavigationLink(destination: SettingsView()) {
                    Image(systemName: "gearshape")
                        .font(.title3)
                }
            }
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            TaskEditorView(
                viewModel: TaskEditorViewModel(tasks: env.tasks),
                onSaved: { vm.load() }
            )
        }
        .onAppear {
            vm.load()
            try? env.scheduler.startDailyMonitoring()
        }
    }

    // MARK: - Task list

    @ViewBuilder
    private func taskList(vm: HomeViewModel) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Today's Mission")
                .font(.headline)
                .padding(.horizontal)

            LazyVStack(spacing: 0) {
                ForEach(vm.tasks, id: \.id) { task in
                    TaskRowView(task: task) {
                        Haptics.tap()
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                            vm.toggle(task)
                        }
                        if task.isDone {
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

    // MARK: - Empty state

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "checkmark.seal")
                .font(.system(size: 52))
                .foregroundStyle(.secondary)
            Text("No tasks for today")
                .font(.headline)
                .foregroundStyle(.secondary)
            Text("Tap + to add your first task.")
                .font(.subheadline)
                .foregroundStyle(.tertiary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 60)
    }

    // MARK: - Setup

    private func setupViewModel() {
        let vm = HomeViewModel(service: env.tasks, restrictions: env.restrictions)
        vm.load()

        // Seed sample tasks if today is empty
        if vm.tasks.isEmpty {
            seedSampleTasks(using: env.tasks)
            vm.load()
        }

        viewModel = vm
    }
}

#Preview {
    NavigationStack {
        HomeView()
    }
    .environment(AppEnvironment(context: {
        let container = try! ModelContainer(for: ModelContainer.noEscapeSchema,
                                            configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        return container.mainContext
    }()))
}
