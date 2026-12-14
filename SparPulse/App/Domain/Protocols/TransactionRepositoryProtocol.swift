//
//  TransactionRepositoryProtocol.swift
//  SparPulse
//
//  Created by Yasser Ghannam on 08.12.26.
//

import Foundation

protocol TransactionRepositoryProtocol: Sendable {
	func fetchTransactions() async throws -> [Transaction]
	func addTransaction(_ transaction: Transaction) async throws
	func deleteTransaction(id: UUID) async throws

	func fetchGoals() async throws -> [SavingsGoal]
	func saveGoal(_ goal: SavingsGoal) async throws
}
