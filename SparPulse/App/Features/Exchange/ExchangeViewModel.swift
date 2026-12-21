import Foundation
import Observation

@MainActor
@Observable
final class ExchangeViewModel {
    static let currencies = ["EUR", "USD", "GBP", "CHF", "JPY", "CAD", "AUD", "SEK", "NOK", "PLN"]
    private let service: any ExchangeRateServiceProtocol
    private(set) var rates: ExchangeRate?
    private(set) var loading = false
    private(set) var failed = false
    var source = "EUR"
    var destination = "USD"
    var amount = "100"

    init(service: any ExchangeRateServiceProtocol) {
        self.service = service
    }

    var input: Decimal? {
        TransactionAmount.parse(amount, allowZero: true)
    }

    // One EUR quote table supports both directions and cross-currency conversions.
    var rate: Decimal? {
        if source == destination { return 1 }
        guard let from = quote(source), let to = quote(destination) else { return nil }
        return to / from
    }

    var result: Decimal? {
        guard let input, let rate else { return nil }
        return input * rate
    }

    private func quote(_ currency: String) -> Decimal? {
        if currency == "EUR" { return 1 }
        guard let value = rates?.rates[currency], value.isFinite, value > 0 else { return nil }
        return Decimal(string: String(value), locale: Locale(identifier: "en_US_POSIX"))
    }

    func swapCurrencies() {
        (source, destination) = (destination, source)
    }

    func refresh() async {
        guard !loading else { return }
        loading = true
        failed = false
        defer { loading = false }
        do {
            let response = try await service.fetchLatestRates(
                base: "EUR", symbols: Array(Self.currencies.dropFirst())
            )
            try Task.checkCancellation()
            guard response.base == "EUR", !response.rates.isEmpty else {
                throw NetworkError.invalidResponse
            }
            rates = response
        } catch {
            if !Task.isCancelled { failed = true }
        }
    }
}
