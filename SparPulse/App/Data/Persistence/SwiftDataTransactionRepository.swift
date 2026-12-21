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

    func saveTransaction(_ transaction: Transaction) async throws {
        if let entity = try find(id: transaction.id) {
            entity.title = transaction.title
            entity.amount = transaction.amount
            entity.typeRawValue = transaction.type.rawValue
            entity.categoryRawValue = transaction.category.rawValue
            entity.date = transaction.date
            entity.isRecurring = transaction.isRecurring
        } else {
            modelContext.insert(TransactionEntity(from: transaction))
        }
        try persist()
    }

    func deleteTransaction(id: UUID) async throws {
        guard let entity = try find(id: id) else { return }
        modelContext.delete(entity)
        try persist()
    }

    private func find(id: UUID) throws -> TransactionEntity? {
        var descriptor = FetchDescriptor<TransactionEntity>(
            predicate: #Predicate { $0.id == id }
        )
        descriptor.fetchLimit = 1
        return try modelContext.fetch(descriptor).first
    }

    private func persist() throws {
        do {
            try modelContext.save()
        } catch {
            modelContext.rollback()
            throw error
        }
    }
}
