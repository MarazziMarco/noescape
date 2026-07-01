import SwiftUI

struct ProgressCard: View {
    let completed: Int
    let total: Int
    let progress: Double   // 0.0 – 1.0

    var body: some View {
        GlassCard {
            VStack(alignment: .leading, spacing: 12) {
                // Header row
                HStack {
                    Label("Today's Progress", systemImage: "chart.bar.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(completed)/\(total) Completed")
                        .font(.subheadline.weight(.bold))
                        .monospacedDigit()
                        .foregroundStyle(.primary)
                }

                // Animated progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        // Track
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(.secondary.opacity(0.2))
                            .frame(height: 10)

                        // Fill
                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                            .fill(barGradient)
                            .frame(
                                width: max(0, geo.size.width * progress),
                                height: 10
                            )
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: progress)
                    }
                }
                .frame(height: 10)
            }
        }
    }

    private var barGradient: LinearGradient {
        LinearGradient(
            colors: [.accentColor, .purple],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        ProgressCard(completed: 2, total: 4, progress: 0.5)
        ProgressCard(completed: 0, total: 3, progress: 0.0)
        ProgressCard(completed: 3, total: 3, progress: 1.0)
    }
    .padding()
}
