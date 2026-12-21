import Foundation
import SwiftData
import Testing
@testable import SparPulse

@MainActor
struct TransactionsViewModelTests {
    @Test func editingPreservesIdentityAndRefreshesDashboard() async throws {
        let container = try ModelContainer(for: TransactionEntity.self,
                                           configurations: ModelConfiguration(isStoredInMemoryOnly: true))
        let model = TransactionsViewModel(
            repository: SwiftDataTransactionRepository(modelContainer: container),
            snapshot: FinanceSnapshot(transactions: [], goals: [])
        )
        var entry = Transaction(title: "Lunch", amount: 10, type: .expense, category: .other)
        try await model.save(entry)
        let month = try #require(model.dashboard.months.first)
        model.dashboard.selectedMonth = month
        #expect(model.dashboard.dashboard.expenses == 10)

        entry.title = "Salary"
        entry.amount = 123.45
        entry.type = .income
        entry.isRecurring = true
        entry.category = .salary
        try await model.save(entry)
        let reader = SwiftDataTransactionRepository(modelContainer: container)
        let saved = try await reader.fetchTransactions()
        #expect(saved == [entry])
        #expect(model.dashboard.selectedMonth == month)
        #expect(model.dashboard.dashboard.income == 123.45)
        #expect(model.dashboard.dashboard.expenses == 0)

        model.search = " sal "
        model.category = .other
        #expect(model.filtered.isEmpty)
        model.category = .salary
        #expect(model.filtered == [entry])
        model.search = "lunch"
        #expect(model.filtered.isEmpty)

        try await model.delete(entry)
        #expect(model.dashboard.selectedMonth == nil)
        #expect(model.dashboard.fullHistory.transactions.isEmpty)
        let remaining = try await reader.fetchTransactions()
        #expect(remaining.isEmpty)
    }

    @Test func validatesDecimalAmounts() {
        #expect(TransactionAmount.parse("12,34") == 12.34)
        #expect(TransactionAmount.parse(" 12.34 ") == 12.34)
        for invalid in ["", "0", "-2", "2.345", "1,2.3", "12abc"] {
            #expect(TransactionAmount.parse(invalid) == nil)
        }
    }
}
