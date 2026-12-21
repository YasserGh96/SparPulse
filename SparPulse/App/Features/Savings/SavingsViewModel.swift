import Foundation
import Observation

@MainActor
@Observable
final class SavingsViewModel {
    enum Failure: Error {
        case invalidGoal, invalidContribution, busy
    }

    private let repository: any SavingsGoalRepositoryProtocol
    private(set) var goals: [SavingsGoal]
    private(set) var saving = false

    init(repository: any SavingsGoalRepositoryProtocol, goals: [SavingsGoal]) {
        self.repository = repository
        self.goals = goals
    }

    func save(_ goal: SavingsGoal) async throws {
        guard !saving else { throw Failure.busy }
        var updated = goal
        updated.name = goal.name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !updated.name.isEmpty, updated.targetAmount > 0,
              updated.currentAmount >= 0 else { throw Failure.invalidGoal }
        saving = true
        defer { saving = false }
        try await repository.saveGoal(updated)
        goals.removeAll { $0.id == updated.id }
        goals.append(updated)
        goals.sort { $0.name < $1.name }
    }

    func contribute(_ amount: Decimal, to id: UUID) async throws {
        guard var goal = goals.first(where: { $0.id == id }),
              amount > 0, amount <= goal.remainingAmount else {
            throw Failure.invalidContribution
        }
        goal.currentAmount += amount
        try await save(goal)
    }

    func delete(_ id: UUID) async throws {
        guard !saving else { throw Failure.busy }
        saving = true
        defer { saving = false }
        try await repository.deleteGoal(id: id)
        goals.removeAll { $0.id == id }
    }
}
