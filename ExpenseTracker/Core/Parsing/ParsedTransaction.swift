import Foundation

struct ParsedTransaction {
    let amount:        Double
    let merchant:      String
    let bank:          String    // "barq" | "alrajhi" | "unknown"
    let date:          Date?
    let categoryGuess: String    // maps to Category.rawValue

    var debugDescription: String {
        """
        ── ParsedTransaction ──────────────────
          Bank     : \(bank)
          Amount   : SAR \(String(format: "%.2f", amount))
          Merchant : \(merchant)
          Category : \(categoryGuess)
          Date     : \(date?.formatted() ?? "nil")
        ───────────────────────────────────────
        """
    }
}
