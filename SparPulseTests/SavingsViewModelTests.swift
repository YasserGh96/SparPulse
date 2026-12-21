import Foundation
import Testing
@testable import SparPulse

@MainActor
struct SavingsViewModelTests {
    @Test func goalLifecyclePreservesTransactions() async throws {
        let source = try DependencyContainer.demo()
        let repository = source.savingsGoals
        let existing = try await repository.fetchGoals()
        let transactions = try await source.transactions.fetchTransactions()
        let model = SavingsViewModel(repository: repository, goals: existing)
        var goal = SavingsGoal(name: "Bike", targetAmount: 300, deadline: .now)
        try await model.save(goal)
        goal.name = "City bike"
        goal.deadline = nil
        try await model.save(goal)
        try await model.contribute(25.50, to: goal.id)
        try await model.contribute(274.50, to: goal.id)
        goal.currentAmount = 300
        #expect(model.goals.filter { $0.id == goal.id } == [goal])
        let reader = SwiftDataSavingsGoalRepository(modelContainer: source.modelContainer)
        let stored = try await reader.fetchGoals()
        #expect(stored.contains(goal))
        try await model.delete(goal.id)
        let remaining = try await repository.fetchGoals()
        let after = try await source.transactions.fetchTransactions()
        #expect(remaining == existing)
        #expect(model.goals == existing)
        #expect(after == transactions)
    }

    @Test func invalidContributionsDoNotChangeBalance() async throws {
        let source = try DependencyContainer.demo()
        let goals = try await source.savingsGoals.fetchGoals()
        let model = SavingsViewModel(repository: source.savingsGoals, goals: goals)
        let goal = try #require(goals.first)
        for amount in [0, -1, goal.remainingAmount + 1] {
            do {
                try await model.contribute(amount, to: goal.id)
                Issue.record("Invalid contribution was accepted")
            } catch SavingsViewModel.Failure.invalidContribution {}
        }
        #expect(model.goals == goals)
        #expect(TransactionAmount.parse("0", allowZero: true) == 0)
    }
}
