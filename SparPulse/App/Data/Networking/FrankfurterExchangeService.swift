//
//  FrankfurterExchangeService.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 15.12.26.
//

import Foundation

final class FrankfurterExchangeService: ExchangeRateServiceProtocol {
	private let session: URLSession
	private let baseURL: String

	init(
		session: URLSession = .shared,
		baseURL: String = "https://api.frankfurter.app"
	) {
		self.session = session
		self.baseURL = baseURL
	}

	func fetchLatestRates(base: String, symbols: [String]) async throws -> ExchangeRate {
		guard var components = URLComponents(string: "\(baseURL)/latest") else {
			throw NetworkError.invalidURL
		}

		var queryItems = [URLQueryItem(name: "from", value: base.uppercased())]
		if !symbols.isEmpty {
			let formattedSymbols = symbols.map { $0.uppercased() }.joined(separator: ",")
			queryItems.append(URLQueryItem(name: "to", value: formattedSymbols))
		}
		components.queryItems = queryItems

		guard let url = components.url else {
			throw NetworkError.invalidURL
		}

		let data: Data
		let response: URLResponse

		do {
			(data, response) = try await session.data(from: url)
		} catch {
			throw NetworkError.networkFailure(error.localizedDescription)
		}

		guard let httpResponse = response as? HTTPURLResponse else {
			throw NetworkError.invalidResponse
		}

		guard (200...299).contains(httpResponse.statusCode) else {
			throw NetworkError.httpStatusError(statusCode: httpResponse.statusCode)
		}

		do {
			let decoder = JSONDecoder()
			return try decoder.decode(ExchangeRate.self, from: data)
		} catch {
			throw NetworkError.decodingError(error.localizedDescription)
		}
	}
}
