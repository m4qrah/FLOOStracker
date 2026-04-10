import Foundation

enum MerchantCleaner {

    // MARK: - Noise keywords stripped before normalization
    private static let noiseKeywords: [String] = [
        "مدى", "ابل باي", "مدى-ابل باي", "apple pay",
        "شراء", "purchase", "payment",
        "رصيد", "بطاقة", "المحفظة",
        "ltd", "llc", "co.", "company",
        "مؤسسة", "شركة"
    ]

    // MARK: - Public entry point
    /// Returns a cleaned, display-ready merchant name.
    static func clean(_ raw: String) -> String {
        let normalized = normalize(raw)
        let display    = toDisplayCase(normalized)
        return display.isEmpty ? raw : display
    }

    // MARK: - Normalize → canonical lowercase key
    /// "ALBAIK", "Albaik", "AL Baik" all → "albaik" / "al baik"
    /// Used for deduplication and comparison.
    static func normalize(_ raw: String) -> String {
        var result = raw

        // Strip noise keywords
        for noise in noiseKeywords {
            result = result.replacingOccurrences(
                of: noise,
                with: "",
                options: [.caseInsensitive, .diacriticInsensitive]
            )
        }

        // Lowercase
        result = result.lowercased()

        // Keep only: a-z, 0-9, Arabic block, spaces
        result = result.unicodeScalars
            .map { scalar -> Character in
                let isLatin  = scalar.value >= 0x0061 && scalar.value <= 0x007A
                let isDigit  = scalar.value >= 0x0030 && scalar.value <= 0x0039
                let isArabic = scalar.value >= 0x0600 && scalar.value <= 0x06FF
                let isSpace  = scalar.value == 0x0020
                return (isLatin || isDigit || isArabic || isSpace)
                    ? Character(scalar)
                    : Character(" ")
            }
            .reduce("") { $0 + String($1) }

        // Collapse spaces
        result = result
            .components(separatedBy: .whitespaces)
            .filter { !$0.isEmpty }
            .joined(separator: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        return result
    }

    // MARK: - Display-case formatting
    /// "halaq aly" → "Halaq Aly"
    private static func toDisplayCase(_ normalized: String) -> String {
        normalized
            .components(separatedBy: " ")
            .map { word in
                guard !word.isEmpty else { return word }
                return word.prefix(1).uppercased() + word.dropFirst()
            }
            .joined(separator: " ")
    }
}
