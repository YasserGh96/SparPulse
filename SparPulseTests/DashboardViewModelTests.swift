import Foundation
import Testing
@testable import SparPulse

@MainActor
struct DashboardViewModelTests {
    @Test func monthBoundariesPreserveBalanceAndFullHistory() throws {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = .gmt
        let january = try Date("2026-01-01T00:00:00Z", strategy: .iso8601)
        let salary = Transaction(title: "Salary", amount: 1000, type: .income,
                                 category: .salary, date: january.addingTimeInterval(-1))
        let rent = Transaction(title: "Rent", amount: 750, type: .expense,
                               category: .housing, date: january)
        let entries = [rent, salary]
        let model = DashboardViewModel(snapshot: FinanceSnapshot(transactions: entries, goals: []),
                                       calendar: calendar)
        #expect(model.months.count == 2)
        #expect(model.months.first == january)
        model.selectedMonth = january
        #expect(model.dashboard.transactions == [rent])
        #expect(model.dashboard.income == 0)
        #expect(model.dashboard.expenses == 750)
        #expect(model.dashboard.history.last?.balance == 250)
        #expect(model.fullHistory.transactions == entries)

        model.selectedMonth = model.months.last
        #expect(model.dashboard.transactions == [salary])
        #expect(model.dashboard.history.last?.balance == 1000)
        model.selectedMonth = nil
        #expect(model.dashboard.transactions == entries)
        #expect(model.dashboard.history.map(\.balance) == [1000, 250])
    }

    @Test func emptyStoreHasNoPeriods() {
        let model = DashboardViewModel(snapshot: FinanceSnapshot(transactions: [], goals: []))
        #expect(model.months.isEmpty)
        #expect(model.dashboard.history.isEmpty)
    }
}
