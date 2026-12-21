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
}
