import Foundation

@MainActor
protocol RestrictionManaging {
    /// Apply shields for the currently saved selection.
    func apply()
    /// Remove all shields.
    func clear()
    /// Apply or clear based on whether incomplete tasks remain.
    func sync(hasIncompleteTasks: Bool)
}
