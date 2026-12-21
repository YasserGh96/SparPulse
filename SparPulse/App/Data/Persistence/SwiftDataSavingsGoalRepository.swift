import Foundation
import SwiftData

@ModelActor
actor SwiftDataSavingsGoalRepository: SavingsGoalRepositoryProtocol {
    func fetchGoals() async throws -> [SavingsGoal] {
        let descriptor = FetchDescriptor<SavingsGoalEntity>(
            sortBy: [SortDescriptor(\.name)]
        )
        return try modelContext.fetch(descriptor).map { $0.toDomain() }
    }

    func saveGoal(_ goal: SavingsGoal) async throws {
        if let entity = try findGoal(id: goal.id) {
            entity.name = goal.name
            entity.targetAmount = goal.targetAmount
            entity.currentAmount = goal.currentAmount
            entity.deadline = goal.deadline
        } else {
            modelContext.insert(SavingsGoalEntity(from: goal))
        }
        try saveChanges()
    }

    func deleteGoal(id: UUID) async throws {
        guard let entity = try findGoal(id: id) else { return }
        modelContext.delete(entity)
        try saveChanges()
    }

    private func findGoal(id: UUID) throws -> SavingsGoalEntity? {
        var descriptor = FetchDescriptor<SavingsGoalEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    private func saveChanges() throws {
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
}
