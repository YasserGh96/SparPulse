//
//  TransactionEntity.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 18.12.26.
//

import Foundation
import SwiftData

@Model
final class TransactionEntity {
	@Attribute(.unique) var id: UUID
	var title: String
	var amount: Decimal
	var typeRawValue: String
	var categoryRawValue: String
	var date: Date
	var isRecurring: Bool

	init(from domain: Transaction) {
		self.id = domain.id
		self.title = domain.title
		self.amount = domain.amount
		self.typeRawValue = domain.type.rawValue
		self.categoryRawValue = domain.category.rawValue
		self.date = domain.date
		self.isRecurring = domain.isRecurring
	}

	func toDomain() -> Transaction {
		Transaction(
			id: id,
			title: title,
			amount: amount,
			type: TransactionType(rawValue: typeRawValue) ?? .expense,
			category: TransactionCategory(rawValue: categoryRawValue) ?? .other,
			date: date,
			isRecurring: isRecurring
		)
	}
}
