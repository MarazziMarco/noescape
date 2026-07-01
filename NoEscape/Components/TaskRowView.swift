import SwiftUI

struct TaskRowView: View {
    let task: TaskItem
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Category icon
            ZStack {
                Circle()
                    .fill(task.category.tint.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: task.category.symbolName)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(task.category.tint)
            }

            // Title + priority pill
            VStack(alignment: .leading, spacing: 4) {
                Text(task.title)
                    .font(.body.weight(.medium))
                    .foregroundStyle(task.isDone ? .secondary : .primary)
                    .strikethrough(task.isDone, color: .secondary)
                    .lineLimit(2)

                if let detail = task.detail, !detail.isEmpty {
                    Text(detail)
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                }

                // Priority pill
                PriorityPill(priority: task.priority)
            }

            Spacer(minLength: 0)

            // Checkbox toggle
            Button(action: onToggle) {
                Image(systemName: task.isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 24, weight: .regular))
                    .foregroundStyle(task.isDone ? Color.accentColor : .secondary)
                    .symbolEffect(.bounce, value: task.isDone)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
        .contentShape(Rectangle())
        .opacity(task.isDone ? 0.65 : 1.0)
        .animation(.easeInOut(duration: 0.25), value: task.isDone)
    }
}

// MARK: - Priority Pill

private struct PriorityPill: View {
    let priority: Priority

    var body: some View {
        Text(priority.title)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 6)
            .padding(.vertical, 2)
            .background(priority.tint.opacity(0.18), in: Capsule())
            .foregroundStyle(priority.tint)
    }
}

#Preview {
    List {
        TaskRowView(
            task: TaskItem(title: "Review lecture notes", detail: "Chapter 4", priority: .high, category: .study, dueDate: .now),
            onToggle: {}
        )
        TaskRowView(
            task: TaskItem(title: "Morning run", detail: "30 min", priority: .medium, category: .fitness, dueDate: .now, isDone: true),
            onToggle: {}
        )
        TaskRowView(
            task: TaskItem(title: "Buy groceries", priority: .low, category: .errands, dueDate: .now),
            onToggle: {}
        )
    }
}
