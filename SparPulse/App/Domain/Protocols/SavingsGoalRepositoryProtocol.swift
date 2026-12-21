import Foundation

protocol SavingsGoalRepositoryProtocol: Sendable {
    /// Returns goals in ascending name order.
    func fetchGoals() async throws -> [SavingsGoal]
    /// Inserts a new goal or updates the goal with the same ID.
    func saveGoal(_ goal: SavingsGoal) async throws
    /// Deleting an absent goal has no effect.
    func deleteGoal(id: UUID) async throws
}
