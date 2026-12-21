import Foundation
import Testing
@testable import SparPulse

@MainActor
struct FinanceSnapshotTests {
    @Test func calculatesRunningBalanceInPostingOrder() {
        let income = Transaction(title: "Salary", amount: 100, type: .income,
                                 category: .salary, date: .distantPast)
        let expense = Transaction(title: "Rent", amount: 120.25, type: .expense,
                                  category: .housing, date: .now)
        let snapshot = FinanceSnapshot(transactions: [expense, income], goals: [])
        #expect(snapshot.income == 100)
        #expect(snapshot.expenses == 120.25)
        #expect(snapshot.history.map(\.balance) == [100, -20.25])
        #expect(snapshot.transactions.first == expense)
    }
}
