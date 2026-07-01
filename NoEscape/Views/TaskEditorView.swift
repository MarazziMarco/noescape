import SwiftUI

struct TaskEditorView: View {
    @State var viewModel: TaskEditorViewModel
    var onSaved: () -> Void

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                // MARK: Title
                Section("Title") {
                    TextField("Task title", text: $viewModel.title)
                        .autocorrectionDisabled(false)
                }

                // MARK: Notes
                Section("Notes") {
                    TextField("Optional notes", text: $viewModel.notes, axis: .vertical)
                        .lineLimit(3...6)
                }

                // MARK: Priority
                Section("Priority") {
                    Picker("Priority", selection: $viewModel.priority) {
                        ForEach(Priority.allCases) { p in
                            Text(p.title).tag(p)
                        }
                    }
                    .pickerStyle(.segmented)
                }

                // MARK: Category
                Section("Category") {
                    Picker("Category", selection: $viewModel.category) {
                        ForEach(TaskCategory.allCases) { cat in
                            Label(cat.title, systemImage: cat.symbolName).tag(cat)
                        }
                    }
                }

                // MARK: Date & Time
                Section("Schedule") {
                    DatePicker("Date", selection: $viewModel.date, displayedComponents: .date)
                    DatePicker("Time", selection: $viewModel.time, displayedComponents: .hourAndMinute)
                }
            }
            .navigationTitle("New Task")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        save()
                    }
                    .disabled(!viewModel.canSave)
                }
            }
        }
    }

    // MARK: - Actions

    private func save() {
        do {
            try viewModel.save()
            Haptics.success()
            onSaved()
            dismiss()
        } catch {
            // Non-fatal: the error is surfaced by HomeViewModel on reload
        }
    }
}

#Preview {
    // Preview requires a fake service — use a simple stub
    final class PreviewTaskService: TaskServicing {
        func todaysTasks() throws -> [TaskItem] { [] }
        func incompleteCount() throws -> Int { 0 }
        func add(_ task: TaskItem) throws {}
        func delete(_ task: TaskItem) throws {}
        func setDone(_ task: TaskItem, done: Bool) throws {}
    }

    return TaskEditorView(
        viewModel: TaskEditorViewModel(tasks: PreviewTaskService()),
        onSaved: {}
    )
}
