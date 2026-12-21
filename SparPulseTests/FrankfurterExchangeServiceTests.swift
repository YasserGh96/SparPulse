import Foundation
import Testing
@testable import SparPulse

@MainActor
struct FrankfurterExchangeServiceTests {
    @Test func normalizesCurrenciesAndDecodesRates() async throws {
        let rates = try await fetch(symbols: ["usd", "gbp"])
        #expect(rates == ExchangeRate(base: "EUR", date: "2026-01-02",
                                      rates: ["USD": 1.17, "GBP": 0.87]))
    }

    @Test func omitsFilterForEmptySymbols() async throws {
        let rates = try await fetch()
        #expect(rates.rates == ["JPY": 180])
    }

    @Test func rejectsHTTPFailureBeforeDecoding() async {
        await #expect(throws: NetworkError.httpStatusError(statusCode: 503)) {
            try await fetch(host: "unavailable.test")
        }
    }

    @Test func reportsMalformedPayload() async throws {
        do {
            _ = try await fetch(host: "malformed.test")
            Issue.record("Expected a decoding error")
        } catch NetworkError.decodingError { }
    }

    @Test func reportsTransportFailure() async throws {
        do {
            _ = try await fetch(host: "offline.test")
            Issue.record("Expected a network failure")
        } catch NetworkError.networkFailure { }
    }

    private func fetch(host: String = "rates.test", symbols: [String] = []) async throws -> ExchangeRate {
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [RateStub.self]
        let session = URLSession(configuration: configuration)
        defer { session.invalidateAndCancel() }
        let service = FrankfurterExchangeService(session: session, baseURL: "https://\(host)")
        return try await service.fetchLatestRates(base: "eur", symbols: symbols)
    }
}

// Route by request so parallel tests never share mutable stub state.
private final class RateStub: URLProtocol, @unchecked Sendable {
    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }

    override func startLoading() {
        guard let url = request.url, url.host != "offline.test" else {
            client?.urlProtocol(self, didFailWithError: URLError(.notConnectedToInternet))
            return
        }
        let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems ?? []
        let expected = [URLQueryItem(name: "from", value: "EUR")]
        let filtered = expected + [URLQueryItem(name: "to", value: "USD,GBP")]
        let valid = url.path == "/latest" && (query == expected || query == filtered)
        let status = valid ? (url.host == "unavailable.test" ? 503 : 200) : 400
        guard let response = HTTPURLResponse(url: url, statusCode: status,
                                             httpVersion: nil, headerFields: nil) else {
            client?.urlProtocol(self, didFailWithError: URLError(.badServerResponse))
            return
        }
        let rates = query == filtered ? #"{"USD":1.17,"GBP":0.87}"# : #"{"JPY":180}"#
        let json = #"{"base":"EUR","date":"2026-01-02","rates":\#(rates)}"#
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        if status == 200 && url.host != "malformed.test" {
            client?.urlProtocol(self, didLoad: Data(json.utf8))
        }
        client?.urlProtocolDidFinishLoading(self)
    }

    override func stopLoading() {}
}
