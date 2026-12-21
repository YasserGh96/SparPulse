import Foundation
import SwiftData
import Testing
@testable import SparPulse

@MainActor
struct DependencyContainerTests {
    @Test func demoRepositoriesReadTheSeededSnapshot() async throws {
        let sample = MockDataProvider(asOf: Date(timeIntervalSince1970: 1_800_000_000), timeZone: .gmt)
        let dependencies = try DependencyContainer.demo(sample)
        #expect(dependencies.modelContainer.configurations.allSatisfy { $0.isStoredInMemoryOnly })

        let transactions = try await dependencies.transactions.fetchTransactions()
        let goals = try await dependencies.savingsGoals.fetchGoals()
        #expect(transactions == sample.transactions)
        #expect(goals == sample.goals.sorted { $0.name < $1.name })
    }

    @Test func demoChangesAreIsolatedBetweenContainers() async throws {
        let sample = MockDataProvider()
        let first = try DependencyContainer.demo(sample)
        let second = try DependencyContainer.demo(sample)
        let transaction = try #require(sample.transactions.first)
        try await first.transactions.deleteTransaction(id: transaction.id)

        let remaining = try await first.transactions.fetchTransactions()
        let untouched = try await second.transactions.fetchTransactions()
        #expect(remaining == Array(sample.transactions.dropFirst()))
        #expect(untouched == sample.transactions)
    }
}
