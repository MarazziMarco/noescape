import SwiftUI

/// Named `TaskCategory` to avoid colliding with the system `Category` typealias contexts.
enum TaskCategory: String, Codable, CaseIterable, Identifiable {
    case study, work, fitness, home, errands, other

    var id: String { rawValue }

    var title: String {
        switch self {
        case .study: "Study"
        case .work: "Work"
        case .fitness: "Fitness"
        case .home: "Home"
        case .errands: "Errands"
        case .other: "Other"
        }
    }

    var symbolName: String {
        switch self {
        case .study: "book.fill"
        case .work: "briefcase.fill"
        case .fitness: "figure.run"
        case .home: "house.fill"
        case .errands: "cart.fill"
        case .other: "square.grid.2x2.fill"
        }
    }

    var tint: Color {
        switch self {
        case .study: .blue
        case .work: .indigo
        case .fitness: .green
        case .home: .orange
        case .errands: .pink
        case .other: .gray
        }
    }
}
