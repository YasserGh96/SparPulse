//
//  ExchangeRate.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 08.12.26.
//

import Foundation

struct ExchangeRate: Codable, Equatable, Sendable {
	let base: String
	let date: String
	let rates: [String: Double]
}
