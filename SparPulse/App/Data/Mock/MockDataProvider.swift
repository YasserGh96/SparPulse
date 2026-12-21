import Foundation

/// A read-only demo snapshot covering the current calendar month and five prior months.
struct MockDataProvider {
    let transactions: [Transaction]
    let goals: [SavingsGoal]

    init(asOf date: Date = .now, timeZone: TimeZone = .current) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let start = calendar.dateInterval(of: .month, for: date)?.start ?? date
        var entries: [Transaction] = []

        for offset in -5...0 {
            guard let month = calendar.date(byAdding: .month, value: offset, to: start) else {
                continue
            }
            let year = calendar.component(.year, from: month)
            let number = calendar.component(.month, from: month)

            func add(_ day: Int, _ title: String, _ amount: Decimal,
                     _ category: TransactionCategory, recurring: Bool = false) {
                guard let posted = calendar.date(byAdding: .day, value: day - 1, to: month),
                      posted <= date else { return }

                // Each scheduled day has one entry. Its identity survives a rolling month change.
                let id = Self.demoID(year: year, month: number, slot: day)
                entries.append(Transaction(
                    id: id, title: title, amount: amount,
                    type: category == .salary ? .income : .expense,
                    category: category, date: posted, isRecurring: recurring
                ))
            }

            // Vary discretionary spending in whole cents without randomizing previews.
            func spending(_ cents: Int, _ multiplier: Int) -> Decimal {
                Decimal(cents + (number * multiplier) % 2400) / 100
            }

            add(1, "Salary", 3200, .salary, recurring: true)
            add(2, "Rent", 950, .housing, recurring: true)
            add(3, "Deutsche Bahn", 63, .transport, recurring: true)
            add(4, "REWE", spending(5440, 713), .groceries)
            add(5, "Emergency fund", 250, .savings, recurring: true)
            add(7, "Spotify", 12.99, .subscriptions, recurring: true)
            add(9, "Dinner with friends", spending(3150, 521), .other)
            add(11, "Lidl", spending(3985, 947), .groceries)
            add(13, "Electricity", 78, .housing, recurring: true)
            add(15, "Vacation fund", 150, .savings, recurring: true)
            add(17, "Netflix", 13.99, .subscriptions, recurring: true)
            add(18, "ALDI", spending(4560, 337), .groceries)
            add(21, "Cinema", spending(1350, 419), .other)
            add(23, "MacBook fund", 100, .savings, recurring: true)
            add(25, "REWE", spending(6150, 853), .groceries)
            add(28, "Restaurant", spending(3850, 631), .other)
        }
        transactions = entries.reversed()

        func contributions(to title: String) -> Decimal {
            entries.filter { $0.category == .savings && $0.title == title }
                .reduce(0) { $0 + $1.amount }
        }

        goals = [
            SavingsGoal(id: Self.demoID(slot: 1), name: "Emergency fund",
                        targetAmount: 6000, currentAmount: contributions(to: "Emergency fund")),
            SavingsGoal(id: Self.demoID(slot: 2), name: "Vacation",
                        targetAmount: 2000, currentAmount: contributions(to: "Vacation fund"),
                        deadline: calendar.date(byAdding: .month, value: 8, to: start)),
            SavingsGoal(id: Self.demoID(slot: 3), name: "MacBook",
                        targetAmount: 1800, currentAmount: contributions(to: "MacBook fund"),
                        deadline: calendar.date(byAdding: .month, value: 13, to: start))
        ]
    }

    private static func demoID(year: Int = 0, month: Int = 0, slot: Int) -> UUID {
        UUID(uuid: (0x53, 0x50, 0x41, 0x52, 0x44, 0x45, 0x40, 0, 0x80, 0, 0, 0,
                    UInt8(truncatingIfNeeded: year >> 8), UInt8(truncatingIfNeeded: year),
                    UInt8(month), UInt8(slot)))
    }
}
