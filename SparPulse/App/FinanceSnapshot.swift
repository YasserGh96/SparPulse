import Foundation

struct FinanceSnapshot {
    let transactions: [Transaction]
    let goals: [SavingsGoal]
    let income: Decimal
    let expenses: Decimal
    let history: [BalancePoint]

    struct BalancePoint: Identifiable {
        let id: UUID
        let date: Date
        let balance: Decimal
    }

    // Repositories return newest first. Accumulate in posting order for the chart.
    init(transactions: [Transaction], goals: [SavingsGoal], openingBalance: Decimal = 0) {
        self.transactions = transactions
        self.goals = goals
        var earned: Decimal = 0
        var spent: Decimal = 0
        history = transactions.reversed().map { entry in
            if entry.type == .income {
                earned += entry.amount
            } else {
                spent += entry.amount
            }
            return BalancePoint(id: entry.id, date: entry.date, balance: openingBalance + earned - spent)
        }
        income = earned
        expenses = spent
    }
}
