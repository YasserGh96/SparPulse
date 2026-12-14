//
//  Transaction.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 08.12.26.
//

import Foundation

enum TransactionType: String, Codable, CaseIterable, Sendable {
	case income
	case expense
}

enum TransactionCategory: String, Codable, CaseIterable, Identifiable, Sendable {
	case salary = "Salary"
	case housing = "Housing"
	case groceries = "Groceries"
	case transport = "Transport"
	case subscriptions = "Subscriptions"
	case savings = "Savings"
	case other = "Other"

	var id: String { rawValue }
}

struct Transaction: Identifiable, Codable, Equatable, Sendable {
	let id: UUID
	var title: String
	var amount: Decimal
	var type: TransactionType
	var category: TransactionCategory
	var date: Date
	var isRecurring: Bool

	init(
		id: UUID = UUID(),
		title: String,
		amount: Decimal,
		type: TransactionType,
		category: TransactionCategory,
		date: Date = .now,
		isRecurring: Bool = false
	) {
		self.id = id
		self.title = title
		self.amount = amount
		self.type = type
		self.category = category
		self.date = date
		self.isRecurring = isRecurring
	}
}
