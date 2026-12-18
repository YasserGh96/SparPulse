//
//  Untitled.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 18.12.26.
//

import Foundation
import SwiftData

@Model
final class SavingsGoalEntity {
	@Attribute(.unique) var id: UUID
	var name: String
	var targetAmount: Decimal
	var currentAmount: Decimal
	var deadline: Date?

	init(from domain: SavingsGoal) {
		self.id = domain.id
		self.name = domain.name
		self.targetAmount = domain.targetAmount
		self.currentAmount = domain.currentAmount
		self.deadline = domain.deadline
	}

	func toDomain() -> SavingsGoal {
		SavingsGoal(
			id: id,
			name: name,
			targetAmount: targetAmount,
			currentAmount: currentAmount,
			deadline: deadline
		)
	}
}
