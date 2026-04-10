import CoreData
import Foundation

final class TransactionService {

    // MARK: - Singleton
    static let shared = TransactionService()
    private init() {}

    // MARK: - Dependencies
    private let parser      = SMSParserService.shared
    private let persistence = PersistenceController.shared
    private let notifier    = NotificationManager.shared

    // MARK: - ─────────────────────────────────────────
    // MARK: PUBLIC ENTRY POINT
    // MARK: ─────────────────────────────────────────

    /// Accepts a raw SMS string, parses it, saves to CoreData,
    /// and fires a local notification. Silent no-op on failure.
    func handleIncomingSMS(_ text: String) {
        guard let parsed = parser.parse(message: text) else {
            print("⚠️ TransactionService: could not parse SMS.")
            return
        }

        guard !isDuplicate(parsed) else {
            print("⚠️ TransactionService: duplicate transaction, skipping.")
            return
        }

        let context = persistence.container.viewContext
        let entity  = buildEntity(from: parsed, in: context)

        do {
            try context.save()
            print("✅ Saved: \(entity.merchant ?? "") — SAR \(entity.amount)")
        } catch {
            context.rollback()
            print("❌ CoreData save failed: \(error.localizedDescription)")
            return
        }

        notifier.sendTransactionSaved(
            amount:   parsed.amount,
            merchant: parsed.merchant
        )
    }

    // MARK: - ─────────────────────────────────────────
    // MARK: MAPPING
    // MARK: ─────────────────────────────────────────

    private func buildEntity(
        from parsed: ParsedTransaction,
        in context: NSManagedObjectContext
    ) -> TransactionEntity {
        let entity         = TransactionEntity(context: context)
        entity.id          = UUID()
        entity.amount      = parsed.amount
        entity.merchant    = parsed.merchant
        entity.bank        = parsed.bank
        entity.category    = parsed.categoryGuess
        entity.date        = parsed.date ?? Date()
        entity.accountType = mapAccountType(for: parsed.bank)
        entity.notes       = nil
        entity.latitude    = 0.0
        entity.longitude   = 0.0
        entity.createdAt   = Date()
        return entity
    }

    // MARK: - Helpers

    /// Bank → default account type
    private func mapAccountType(for bank: String) -> String {
        switch bank {
        case "barq":    return AccountType.daily.rawValue
        case "alrajhi": return AccountType.bills.rawValue
        default:        return AccountType.daily.rawValue
        }
    }

    /// Prevent saving the same transaction twice.
    /// Matches: amount + merchant + date within 60-second window.
    private func isDuplicate(_ parsed: ParsedTransaction) -> Bool {
        let context     = persistence.container.viewContext
        let request     = NSFetchRequest<TransactionEntity>(entityName: "TransactionEntity")
        let targetDate  = parsed.date ?? Date()
        let windowStart = targetDate.addingTimeInterval(-60)
        let windowEnd   = targetDate.addingTimeInterval(60)

        request.predicate = NSCompoundPredicate(andPredicateWithSubpredicates: [
            NSPredicate(format: "amount == %lf",            parsed.amount),
            NSPredicate(format: "merchant == %@",           parsed.merchant),
            NSPredicate(format: "date >= %@ AND date <= %@",
                        windowStart as NSDate,
                        windowEnd   as NSDate)
        ])
        request.fetchLimit = 1

        return ((try? context.count(for: request)) ?? 0) > 0
    }
}
