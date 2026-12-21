import Foundation
import Testing
@testable import SparPulse

@MainActor
struct MockDataProviderTests {
    private func snapshot(_ date: Date) -> MockDataProvider {
        MockDataProvider(asOf: date, timeZone: .gmt)
    }

    @Test func coversSixMonthsAcrossNewYear() throws {
        let date = try Date("2026-01-01T00:00:00Z", strategy: .iso8601)
        let entries = snapshot(date).transactions
        let salaries = entries.filter { $0.type == .income }
        #expect(salaries.count == 6)
        #expect(salaries.allSatisfy { $0.isRecurring && $0.category == .salary })
        #expect(entries.first?.date == date)
        let earliest = try Date("2025-08-01T00:00:00Z", strategy: .iso8601)
        #expect(entries.last?.date == earliest)
        #expect(entries.allSatisfy { $0.date <= date && $0.amount > 0 })
        #expect(entries.map(\.date) == entries.map(\.date).sorted(by: >))
    }

    @Test func identitiesAreUniqueAndStableAcrossMonths() throws {
        let date = try Date("2024-02-29T12:00:00Z", strategy: .iso8601)
        let sample = snapshot(date)
        let next = snapshot(date.addingTimeInterval(86400))
        #expect(sample.transactions == snapshot(date).transactions)
        #expect(sample.goals == snapshot(date).goals)
        let ids = sample.transactions.map(\.id) + sample.goals.map(\.id)
        #expect(Set(ids).count == ids.count)
        #expect(sample.goals.map(\.id) == next.goals.map(\.id))
        let latest = try #require(sample.transactions.first)
        #expect(next.transactions.contains(latest))
    }

    @Test func goalsReflectPostedContributions() throws {
        let date = try Date("2026-12-15T12:00:00Z", strategy: .iso8601)
        let sample = snapshot(date)
        let saved = sample.transactions.filter { $0.category == .savings }
            .reduce(Decimal.zero) { $0 + $1.amount }
        #expect(sample.goals.count == 3)
        #expect(sample.goals.reduce(Decimal.zero) { $0 + $1.currentAmount } == saved)
        #expect(saved == 2900)
        #expect(sample.goals.compactMap(\.deadline).allSatisfy { $0 > date })
    }
}
