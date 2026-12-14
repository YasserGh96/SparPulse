//
//  SavingsGoal.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 08.12.26.
//

import Foundation

struct SavingsGoal: Identifiable, Codable, Equatable, Sendable {
	let id: UUID
	var name: String
	var targetAmount: Decimal
	var currentAmount: Decimal
	var deadline: Date?

	init(
		id: UUID = UUID(),
		name: String,
		targetAmount: Decimal,
		currentAmount: Decimal = 0,
		deadline: Date? = nil
	) {
		self.id = id
		self.name = name
		self.targetAmount = targetAmount
		self.currentAmount = currentAmount
		self.deadline = deadline
	}

	var progress: Double {
		guard targetAmount > 0 else { return 0 }
		let ratio = (currentAmount as NSDecimalNumber).doubleValue / (targetAmount as NSDecimalNumber).doubleValue
		return min(max(ratio, 0), 1)
	}

	var remainingAmount: Decimal {
		max(targetAmount - currentAmount, 0)
	}
}
