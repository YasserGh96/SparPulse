import Foundation
import SwiftData
import Testing
@testable import SparPulse

@MainActor
struct TransactionRepositoryTests {
    private let container: ModelContainer

    init() throws {
        container = try ModelContainer(
            for: TransactionEntity.self,
            configurations: ModelConfiguration(isStoredInMemoryOnly: true)
        )
    }

    private func repository() -> SwiftDataTransactionRepository {
        SwiftDataTransactionRepository(modelContainer: container)
    }

    @Test func persistsAllFieldsAndReturnsNewestFirst() async throws {
        let store = repository()
        let initial = try await store.fetchTransactions()
        #expect(initial.isEmpty)

        let salary = Transaction(title: "Salary", amount: 3200, type: .income,
                                 category: .salary, date: Date(timeIntervalSince1970: 100),
                                 isRecurring: true)
        let groceries = Transaction(title: "REWE", amount: 54.23, type: .expense,
                                    category: .groceries, date: Date(timeIntervalSince1970: 200))
        try await store.saveTransaction(salary)
        try await store.saveTransaction(groceries)

        let saved = try await repository().fetchTransactions()
        #expect(saved == [groceries, salary])
    }

    @Test func repeatedDeletionOnlyRemovesMatchingID() async throws {
        let store = repository()
        let first = Transaction(title: "Train", amount: 30, type: .expense, category: .transport)
        let second = Transaction(title: first.title, amount: first.amount, type: first.type,
                                 category: first.category, date: first.date)
        try await store.saveTransaction(first)
        try await store.saveTransaction(second)
        try await store.deleteTransaction(id: first.id)
        try await store.deleteTransaction(id: first.id)

        let saved = try await repository().fetchTransactions()
        #expect(saved == [second])
    }
}
