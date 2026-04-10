import Foundation

// MARK: - String helpers (file-private)

fileprivate extension String {

    /// Splits message into non-empty, trimmed lines
    var cleanLines: [String] {
        components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    /// True if line is "noise" — should be skipped when hunting for merchant
    var isNoiseLine: Bool {
        let noiseKeywords = [
            "رصيد", "بطاقة", "مدى", "ابل باي",
            "شراء", "SAR", "sar",
            "عبر:", "عبر",
            "المبلغ", "نقاط البيع", "إنترنت"
        ]
        let lower = lowercased()

        if range(of: #"^\d{1,2}:\d{2}"#, options: .regularExpression) != nil {
            return true
        }

        return noiseKeywords.contains(where: { lower.contains($0.lowercased()) })
    }

    /// True if line looks like a timestamp "21:35 2/4/26"
    var isTimestamp: Bool {
        range(of: #"^\d{1,2}:\d{2}.*\d{1,2}/\d{1,2}"#, options: .regularExpression) != nil
    }
}

// MARK: - SMSParserService

final class SMSParserService {

    // MARK: - Singleton
    static let shared = SMSParserService()
    private init() {}

    // MARK: - Date formatter — Al Rajhi format "21:35 2/4/26"
    private let alRajhiDateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "HH:mm d/M/yy"
        return f
    }()

    // MARK: - ─────────────────────────────────────────
    // MARK: PUBLIC ENTRY POINT
    // MARK: ─────────────────────────────────────────

    /// Parses a raw SMS string into a ParsedTransaction.
    /// Returns nil if the message does not look like a bank transaction.
    func parse(message: String) -> ParsedTransaction? {
        let lines = message.cleanLines
        guard !lines.isEmpty else { return nil }

        guard let bank   = detectBank(in: message)    else { return nil }
        guard let amount = extractAmount(from: message) else { return nil }

        let rawMerchant = extractMerchant(from: message, bank: bank, lines: lines)
        let merchant    = MerchantCleaner.clean(rawMerchant)

        guard !merchant.isEmpty else { return nil }

        let date     = extractDate(from: message, bank: bank)
        let category = CategoryGuesser.guess(from: merchant)

        return ParsedTransaction(
            amount:        amount,
            merchant:      merchant,
            bank:          bank,
            date:          date,
            categoryGuess: category
        )
    }

    // MARK: - ─────────────────────────────────────────
    // MARK: BANK DETECTION
    // MARK: ─────────────────────────────────────────

    private func detectBank(in message: String) -> String? {
        if message.contains("رصيد المحفظة") ||
           message.contains("بطاقة مدى") {
            return "barq"
        }

        if message.contains("ابل باي") ||
           message.contains("مدى-ابل باي") {
            return "alrajhi"
        }

        // Fallback: شراء + SAR with no Barq markers → alrajhi
        if message.contains("شراء") && containsSARAmount(message) {
            return "alrajhi"
        }

        return nil
    }

    private func containsSARAmount(_ message: String) -> Bool {
        message.range(of: #"SAR\s+\d+(\.\d+)?"#, options: .regularExpression) != nil
    }

    // MARK: - ─────────────────────────────────────────
    // MARK: AMOUNT EXTRACTION
    // MARK: ─────────────────────────────────────────

    private func extractAmount(from message: String) -> Double? {
        // Handles: "SAR 10", "SAR 10.00", "SAR 111.03", "SAR39.10"
        let pattern = #"SAR\s*(\d{1,6}(?:\.\d{1,2})?)"#

        guard
            let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
            let match = regex.firstMatch(
                in: message,
                range: NSRange(message.startIndex..., in: message)
            ),
            let range = Range(match.range(at: 1), in: message)
        else { return nil }

        return Double(message[range])
    }

    // MARK: - ─────────────────────────────────────────
    // MARK: MERCHANT EXTRACTION
    // MARK: ─────────────────────────────────────────

    private func extractMerchant(
        from message: String,
        bank: String,
        lines: [String]
    ) -> String {
        switch bank {
        case "barq":    return extractBarqMerchant(from: message, lines: lines)
        case "alrajhi": return extractAlRajhiMerchant(from: message, lines: lines)
        default:        return fallbackMerchant(from: lines)
        }
    }

    // ── Barq: text after "لدى" ──────────────────────
    private func extractBarqMerchant(from message: String, lines: [String]) -> String {
        let marker = "لدى"

        if let range = message.range(of: marker) {
            let after     = String(message[range.upperBound...])
                .trimmingCharacters(in: .whitespacesAndNewlines)
            let firstLine = after.cleanLines.first ?? ""
            if isMeaningfulMerchant(firstLine) { return firstLine }
        }

        for (i, line) in lines.enumerated() {
            if line.contains(marker), i + 1 < lines.count {
                let candidate = lines[i + 1]
                if isMeaningfulMerchant(candidate) { return candidate }
            }
        }

        return fallbackMerchant(from: lines)
    }

    // ── Al Rajhi: line immediately after SAR line ───
    private func extractAlRajhiMerchant(from message: String, lines: [String]) -> String {
        let sarPattern = #"^SAR\s+\d"#

        for (i, line) in lines.enumerated() {
            let isSARLine = line.range(
                of: sarPattern,
                options: [.regularExpression, .caseInsensitive]
            ) != nil

            if isSARLine {
                for j in (i + 1)..<lines.count {
                    if isMeaningfulMerchant(lines[j]) { return lines[j] }
                }
            }
        }

        return fallbackMerchant(from: lines)
    }

    // ── Universal fallback: last meaningful line ─────
    private func fallbackMerchant(from lines: [String]) -> String {
        for line in lines.reversed() {
            if isMeaningfulMerchant(line) { return line }
        }
        return "Unknown"
    }

    // ── Merchant validity guard ──────────────────────
    private func isMeaningfulMerchant(_ line: String) -> Bool {
        guard !line.isNoiseLine   else { return false }
        guard !line.isTimestamp   else { return false }
        let normalized = MerchantCleaner.normalize(line)
        guard normalized.count >= 3 else { return false }
        return true
    }

    // MARK: - ─────────────────────────────────────────
    // MARK: DATE EXTRACTION
    // MARK: ─────────────────────────────────────────

    private func extractDate(from message: String, bank: String) -> Date? {
        switch bank {
        case "alrajhi": return extractAlRajhiDate(from: message)
        default:        return nil
        }
    }

    private func extractAlRajhiDate(from message: String) -> Date? {
        let pattern = #"(\d{1,2}:\d{2}\s+\d{1,2}/\d{1,2}/\d{2,4})"#

        guard
            let regex = try? NSRegularExpression(pattern: pattern),
            let match = regex.firstMatch(
                in: message,
                range: NSRange(message.startIndex..., in: message)
            ),
            let range = Range(match.range(at: 1), in: message)
        else { return nil }

        let raw = String(message[range])
        let normalised = raw
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")

        return alRajhiDateFormatter.date(from: normalised)
    }
}
