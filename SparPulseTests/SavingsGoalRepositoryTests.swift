import Foundation
import SwiftData
import Testing
@testable import SparPulse

@MainActor
struct SavingsGoalRepositoryTests {
    private let container: ModelContainer

    init() throws {
        container = try ModelContainer(
            for: SavingsGoalEntity.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    private func makeRepository() -> SwiftDataSavingsGoalRepository {
        SwiftDataSavingsGoalRepository(modelContainer: container)
    }

    @Test func persistsGoalsInNameOrder() async throws {
        let repository = makeRepository()
        let initial = try await repository.fetchGoals()
        #expect(initial.isEmpty)

        let trip = SavingsGoal(name: "Trip", targetAmount: 1500, currentAmount: 42.25,
                               deadline: Date(timeIntervalSince1970: 2_000_000_000))
        let bike = SavingsGoal(name: "Bike", targetAmount: 500)
        try await repository.saveGoal(trip)
        try await repository.saveGoal(bike)

        let goals = try await makeRepository().fetchGoals()
        #expect(goals == [bike, trip])
    }

    @Test func updatesAllFieldsWithoutDuplicatingGoal() async throws {
        let repository = makeRepository()
        var goal = SavingsGoal(name: "Trip", targetAmount: 800, deadline: .now)
        try await repository.saveGoal(goal)
        goal.name = "Holiday"
        goal.targetAmount = 1200
        goal.currentAmount = 125.75
        goal.deadline = nil
        try await repository.saveGoal(goal)

        let goals = try await makeRepository().fetchGoals()
        #expect(goals == [goal])
    }

    @Test func repeatedDeletionPreservesOtherGoalsWithSameName() async throws {
        let repository = makeRepository()
        let first = SavingsGoal(name: "Trip", targetAmount: 800)
        let second = SavingsGoal(name: "Trip", targetAmount: 900)
        try await repository.saveGoal(first)
        try await repository.saveGoal(second)
        try await repository.deleteGoal(id: first.id)
        try await repository.deleteGoal(id: first.id)

        let goals = try await makeRepository().fetchGoals()
        #expect(goals == [second])
    }
}
