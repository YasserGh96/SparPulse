import Foundation
import Observation

@MainActor
@Observable
final class DashboardViewModel {
    let fullHistory: FinanceSnapshot
    let months: [Date]
    private let calendar: Calendar
    private(set) var dashboard: FinanceSnapshot
    var selectedMonth: Date? {
        didSet { updateDashboard() }
    }

    init(snapshot: FinanceSnapshot, calendar: Calendar = .current) {
        fullHistory = snapshot
        dashboard = snapshot
        self.calendar = calendar
        months = Set(snapshot.transactions.compactMap {
            calendar.dateInterval(of: .month, for: $0.date)?.start
        }).sorted(by: >)
    }

    private func updateDashboard() {
        guard let selectedMonth,
              let interval = calendar.dateInterval(of: .month, for: selectedMonth) else {
            dashboard = fullHistory
            return
        }
        let entries = fullHistory.transactions.filter {
            $0.date >= interval.start && $0.date < interval.end
        }
        // Only cash flow resets each month. The balance includes all earlier postings.
        let opening = fullHistory.history.last { $0.date < interval.start }?.balance ?? 0
        dashboard = FinanceSnapshot(transactions: entries, goals: fullHistory.goals,
                                    openingBalance: opening)
    }
}
