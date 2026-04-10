import CoreData
import Combine
import Foundation

@MainActor
final class TransactionViewModel: ObservableObject {

    // MARK: - Published state
    @Published private(set) var transactions: [TransactionEntity] = []
    @Published private(set) var isLoading: Bool = false
    @Published var errorMessage: String? = nil

    // MARK: - Dependencies
    private let context: NSManagedObjectContext

    // MARK: - Init
    init(context: NSManagedObjectContext = PersistenceController.shared.container.viewContext) {
        self.context = context
        fetchTransactions()
    }

    // MARK: - Computed
    var totalSpending: Double {
        transactions.reduce(0) { $0 + $1.amount }
    }

    // MARK: - Fetch
    func fetchTransactions() {
        isLoading = true
        defer { isLoading = false }

        do {
            transactions = try context.fetch(TransactionEntity.fetchAll())
        } catch {
            errorMessage = "Failed to load transactions: \(error.localizedDescription)"
        }
    }

    // MARK: - Add
    func addTransaction(
        amount:      Double,
        merchant:    String,
        date:        Date = Date(),
        bank:        Bank,
        accountType: AccountType,
        category:    Category,
        notes:       String? = nil,
        latitude:    Double? = nil,
        longitude:   Double? = nil
    ) {
        TransactionEntity.create(
            amount:      amount,
            merchant:    merchant,
            date:        date,
            bank:        bank,
            accountType: accountType,
            category:    category,
            notes:       notes,
            latitude:    latitude,
            longitude:   longitude,
            context:     context
        )
        save()
    }

    // MARK: - Update
    func updateTransaction(
        _ entity:    TransactionEntity,
        amount:      Double,
        merchant:    String,
        date:        Date,
        bank:        Bank,
        accountType: AccountType,
        category:    Category,
        notes:       String?
    ) {
        entity.amount      = amount
        entity.merchant    = merchant
        entity.date        = date
        entity.bank        = bank.rawValue
        entity.accountType = accountType.rawValue
        entity.category    = category.rawValue
        entity.notes       = notes
        save()
    }

    // MARK: - Delete
    func delete(_ transaction: TransactionEntity) {
        context.delete(transaction)
        save()
    }

    func delete(at offsets: IndexSet) {
        offsets.forEach { context.delete(transactions[$0]) }
        save()
    }

    // MARK: - Filters
    func transactions(for category: Category) -> [TransactionEntity] {
        transactions.filter { $0.category == category.rawValue }
    }

    func transactions(for bank: Bank) -> [TransactionEntity] {
        transactions.filter { $0.bank == bank.rawValue }
    }

    // MARK: - Private save
    private func save() {
        PersistenceController.shared.save()
        fetchTransactions()
    }
}
