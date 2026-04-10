import CoreData
import Foundation

// MARK: - CoreData entity extensions
// Entity name in .xcdatamodeld must be: TransactionEntity
// Codegen must be set to: Manual/None

extension TransactionEntity {

    // MARK: - Convenience initializer
    @discardableResult
    static func create(
        amount:      Double,
        merchant:    String,
        date:        Date,
        bank:        Bank,
        accountType: AccountType,
        category:    Category,
        notes:       String? = nil,
        latitude:    Double? = nil,
        longitude:   Double? = nil,
        context:     NSManagedObjectContext
    ) -> TransactionEntity {
        let t          = TransactionEntity(context: context)
        t.id           = UUID()
        t.amount       = amount
        t.merchant     = merchant
        t.date         = date
        t.bank         = bank.rawValue
        t.accountType  = accountType.rawValue
        t.category     = category.rawValue
        t.notes        = notes
        t.latitude     = latitude  ?? 0.0
        t.longitude    = longitude ?? 0.0
        t.createdAt    = Date()
        return t
    }

    // MARK: - Default fetch request (newest first)
    static func fetchAll() -> NSFetchRequest<TransactionEntity> {
        let request = NSFetchRequest<TransactionEntity>(entityName: "TransactionEntity")
        request.sortDescriptors = [
            NSSortDescriptor(keyPath: \TransactionEntity.date, ascending: false)
        ]
        return request
    }
}

// MARK: - Bank
enum Bank: String, CaseIterable, Identifiable {
    case alrajhi = "alrajhi"
    case barq    = "barq"
    case snb     = "snb"
    case alahli  = "alahli"
    case other   = "other"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .alrajhi: return "Al Rajhi"
        case .barq:    return "Barq"
        case .snb:     return "SNB"
        case .alahli:  return "Al Ahli"
        case .other:   return "Other"
        }
    }
}

// MARK: - AccountType
enum AccountType: String, CaseIterable, Identifiable {
    case daily   = "daily"
    case bills   = "bills"
    case savings = "savings"

    var id: String { rawValue }

    var arabicLabel: String {
        switch self {
        case .daily:   return "يومي"
        case .bills:   return "فواتير"
        case .savings: return "مدخرات"
        }
    }
}

// MARK: - Category
enum Category: String, CaseIterable, Identifiable {
    case food          = "food"
    case transport     = "transport"
    case shopping      = "shopping"
    case health        = "health"
    case utilities     = "utilities"
    case entertainment = "entertainment"
    case services      = "services"
    case other         = "other"

    var id: String { rawValue }

    var arabicLabel: String {
        switch self {
        case .food:          return "طعام ومشروبات"
        case .transport:     return "مواصلات"
        case .shopping:      return "تسوق"
        case .health:        return "صحة"
        case .utilities:     return "فواتير"
        case .entertainment: return "ترفيه"
        case .services:      return "خدمات"
        case .other:         return "أخرى"
        }
    }

    var systemIcon: String {
        switch self {
        case .food:          return "fork.knife"
        case .transport:     return "car.fill"
        case .shopping:      return "bag.fill"
        case .health:        return "heart.fill"
        case .utilities:     return "bolt.fill"
        case .entertainment: return "tv.fill"
        case .services:      return "sparkles"
        case .other:         return "square.grid.2x2.fill"
        }
    }
}
