import SwiftData

@MainActor
struct DependencyContainer {
    let modelContainer: ModelContainer
    let transactions: any TransactionRepositoryProtocol
    let savingsGoals: any SavingsGoalRepositoryProtocol
    let exchangeRates: any ExchangeRateServiceProtocol

    static func live() throws -> Self {
        try Self(inMemory: false)
    }

    #if DEBUG
    static func emptyTestStore() throws -> Self {
        try Self(inMemory: true)
    }
    #endif

    static func demo() throws -> Self {
        try demo(MockDataProvider())
    }

    static func demo(_ sample: MockDataProvider) throws -> Self {
        let dependencies = try Self(inMemory: true)
        let context = ModelContext(dependencies.modelContainer)
        for transaction in sample.transactions {
            context.insert(TransactionEntity(from: transaction))
        }
        for goal in sample.goals {
            context.insert(SavingsGoalEntity(from: goal))
        }
        try context.save()
        return dependencies
    }

    private init(inMemory: Bool) throws {
        let schema = Schema([Item.self, TransactionEntity.self, SavingsGoalEntity.self])
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        let container = try ModelContainer(for: schema, configurations: [configuration])
        modelContainer = container
        transactions = SwiftDataTransactionRepository(modelContainer: container)
        savingsGoals = SwiftDataSavingsGoalRepository(modelContainer: container)
        exchangeRates = FrankfurterExchangeService()
    }
}
