import Foundation
import Testing
@testable import SparPulse

@MainActor
struct ExchangeViewModelTests {
    @Test func convertsAndSwapsWithoutAnotherRequest() async {
        let model = ExchangeViewModel(service: QuoteService())
        await model.refresh()
        model.amount = "10,50"
        #expect(model.result == 13.125)
        model.swapCurrencies()
        #expect(model.source == "USD")
        #expect(model.destination == "EUR")
        #expect(model.result == 8.4)
        model.destination = "GBP"
        #expect(model.result == 6.72)
        model.amount = "invalid"
        #expect(model.result == nil)
    }

    @Test func handlesIdentityAndUnavailableRates() async {
        let model = ExchangeViewModel(service: QuoteService())
        model.destination = "EUR"
        #expect(model.result == 100)
        await model.refresh()
        model.destination = "JPY"
        #expect(model.result == nil)
        model.source = "CHF"
        #expect(model.rate == nil)
    }

    @Test func failedRefreshKeepsPreviousQuote() async {
        let model = ExchangeViewModel(service: QuoteService())
        await model.refresh()
        await model.refresh()
        #expect(model.failed)
        #expect(!model.loading)
        #expect(model.result == 125)
        #expect(model.rates?.date == "2026-01-02")
    }
}

@MainActor
private final class QuoteService: ExchangeRateServiceProtocol {
    private var requested = false

    func fetchLatestRates(base: String, symbols: [String]) async throws -> ExchangeRate {
        guard !requested else { throw NetworkError.invalidResponse }
        requested = true
        return ExchangeRate(base: base, date: "2026-01-02",
                            rates: ["USD": 1.25, "GBP": 0.8, "CHF": 0])
    }
}
