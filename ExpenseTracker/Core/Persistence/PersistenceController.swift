import CoreData

final class PersistenceController {

    // MARK: - Singleton
    static let shared = PersistenceController()

    // MARK: - Preview instance (in-memory)
    static let preview: PersistenceController = {
        let controller = PersistenceController(inMemory: true)
        let context = controller.container.viewContext

        let sample = TransactionEntity(context: context)
        sample.id          = UUID()
        sample.amount      = 45.50
        sample.merchant    = "Starbucks"
        sample.date        = Date()
        sample.bank        = "alrajhi"
        sample.accountType = "daily"
        sample.category    = "food"
        sample.notes       = "Morning coffee"
        sample.createdAt   = Date()

        let sample2 = TransactionEntity(context: context)
        sample2.id          = UUID()
        sample2.amount      = 21.75
        sample2.merchant    = "Albaik"
        sample2.date        = Date().addingTimeInterval(-3600)
        sample2.bank        = "barq"
        sample2.accountType = "daily"
        sample2.category    = "food"
        sample2.createdAt   = Date()

        let sample3 = TransactionEntity(context: context)
        sample3.id          = UUID()
        sample3.amount      = 150.00
        sample3.merchant    = "STC"
        sample3.date        = Date().addingTimeInterval(-86400)
        sample3.bank        = "alrajhi"
        sample3.accountType = "bills"
        sample3.category    = "utilities"
        sample3.createdAt   = Date()

        try? context.save()
        return controller
    }()

    // MARK: - Container
    let container: NSPersistentContainer

    // MARK: - Init
    init(inMemory: Bool = false) {
        container = NSPersistentContainer(name: "ExpenseTracker")

        if inMemory {
            container.persistentStoreDescriptions.first?.url =
                URL(fileURLWithPath: "/dev/null")
        }

        container.loadPersistentStores { _, error in
            if let error {
                fatalError("CoreData failed to load: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    // MARK: - Save
    func save() {
        let context = container.viewContext
        guard context.hasChanges else { return }
        do {
            try context.save()
        } catch {
            print("CoreData save error: \(error.localizedDescription)")
        }
    }
}
