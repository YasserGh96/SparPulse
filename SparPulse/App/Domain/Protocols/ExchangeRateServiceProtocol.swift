//
//  ExchangeRateServiceProtocol.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 08.12.26.
//

import Foundation

protocol ExchangeRateServiceProtocol: Sendable {
	func fetchLatestRates(base: String, symbols: [String]) async throws -> ExchangeRate
}
