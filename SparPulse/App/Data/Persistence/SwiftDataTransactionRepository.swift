//
//  SwiftDataTransactionRepository.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 18.12.26.
//

import Foundation
import SwiftData

@ModelActor
actor SwiftDataTransactionRepository: TransactionRepositoryProtocol {
	func fetchTransactions() async throws -> [Transaction] {
		let descriptor = FetchDescriptor<TransactionEntity>(
			sortBy: [SortDescriptor(\.date, order: .reverse)]
		)
		let entities = try modelContext.fetch(descriptor)
		return entities.map { $0.toDomain() }
	}

	func addTransaction(_ transaction: Transaction) async throws {
		let entity = TransactionEntity(from: transaction)
		modelContext.insert(entity)
		try modelContext.save()
	}

	func deleteTransaction(id: UUID) async throws {
		let descriptor = FetchDescriptor<TransactionEntity>(
			predicate: #Predicate { $0.id == id }
		)
		if let entity = try modelContext.fetch(descriptor).first {
			modelContext.delete(entity)
			try modelContext.save()
		}
	}

	func fetchGoals() async throws -> [SavingsGoal] {
		let descriptor = FetchDescriptor<SavingsGoalEntity>(
			sortBy: [SortDescriptor(\.name, order: .forward)]
		)
		let entities = try modelContext.fetch(descriptor)
		return entities.map { $0.toDomain() }
	}

	func saveGoal(_ goal: SavingsGoal) async throws {
		let goalId = goal.id
		let descriptor = FetchDescriptor<SavingsGoalEntity>(
			predicate: #Predicate { $0.id == goalId }
		)

		if let existing = try modelContext.fetch(descriptor).first {
			existing.name = goal.name
			existing.targetAmount = goal.targetAmount
			existing.currentAmount = goal.currentAmount
			existing.deadline = goal.deadline
		} else {
			let newEntity = SavingsGoalEntity(from: goal)
			modelContext.insert(newEntity)
		}

		try modelContext.save()
	}
}
