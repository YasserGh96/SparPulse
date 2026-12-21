//
//  TransactionRepositoryProtocol.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 08.12.26.
//

import Foundation

protocol TransactionRepositoryProtocol: Sendable {
	func fetchTransactions() async throws -> [Transaction]
	func saveTransaction(_ transaction: Transaction) async throws
	func deleteTransaction(id: UUID) async throws
}
