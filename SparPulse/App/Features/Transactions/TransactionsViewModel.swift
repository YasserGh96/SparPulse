import Foundation
import Observation

@MainActor
@Observable
final class TransactionsViewModel {
    private let repository: any TransactionRepositoryProtocol
    private(set) var dashboard: DashboardViewModel
    private(set) var saving = false
    var search = ""
    var category: TransactionCategory?

    init(repository: any TransactionRepositoryProtocol, snapshot: FinanceSnapshot) {
        self.repository = repository
        dashboard = DashboardViewModel(snapshot: snapshot)
    }

    var filtered: [Transaction] {
        let term = search.trimmingCharacters(in: .whitespacesAndNewlines)
        return dashboard.fullHistory.transactions.filter {
            (category == nil || $0.category == category) &&
            (term.isEmpty || $0.title.localizedStandardContains(term))
        }
    }

    func save(_ entry: Transaction) async throws {
        try await change(entry, deleting: false)
    }

    func delete(_ entry: Transaction) async throws {
        try await change(entry, deleting: true)
    }

    private func change(_ entry: Transaction, deleting: Bool) async throws {
        guard !saving else { throw CocoaError(.userCancelled) }
        saving = true
        defer { saving = false }
        if deleting {
            try await repository.deleteTransaction(id: entry.id)
        } else {
            try await repository.saveTransaction(entry)
        }

        // Publish only committed changes, retaining the selected period if it still exists.
        var entries = dashboard.fullHistory.transactions.filter { $0.id != entry.id }
        if !deleting {
            let index = entries.firstIndex { $0.date < entry.date } ?? entries.endIndex
            entries.insert(entry, at: index)
        }
        let snapshot = FinanceSnapshot(transactions: entries, goals: dashboard.fullHistory.goals)
        let updated = DashboardViewModel(snapshot: snapshot)
        if let month = dashboard.selectedMonth, updated.months.contains(month) {
            updated.selectedMonth = month
        }
        dashboard = updated
    }
}
