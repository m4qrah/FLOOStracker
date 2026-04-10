import Foundation

enum CategoryGuesser {

    private static let rules: [(keywords: [String], category: String)] = [
        (["cafe", "coffee", "كافيه", "قهوة",
          "albaik", "البيك", "restaurant", "مطعم",
          "shawarma", "burger", "pizza", "مطاعم",
          "shafaq", "مطبخ", "grill", "bbq",
          "herfy", "kfc", "mcdonalds", "subway"],        "food"),

        (["pharmacy", "صيدلية", "clinic", "عيادة",
          "hospital", "مستشفى", "dental", "medical",
          "lab", "مختبر"],                               "health"),

        (["laundry", "مغسلة", "dry clean", "تنظيف"],    "services"),

        (["uber", "careem", "taxi", "سيارة",
          "fuel", "وقود", "petrol", "gas station",
          "parking", "مواقف"],                           "transport"),

        (["noon", "amazon", "namshi", "أمازون",
          "متجر", "shop", "store", "mall",
          "hypermarket", "danube", "othaim"],             "shopping"),

        (["stc", "mobily", "zain", "internet",
          "الاتصالات", "كهرباء", "ماء", "water",
          "electricity", "utility"],                      "utilities"),

        (["cinema", "netflix", "gaming", "game",
          "entertainment", "ترفيه"],                     "entertainment"),
    ]

    static func guess(from merchant: String) -> String {
        let lower = merchant.lowercased()
        for rule in rules {
            if rule.keywords.contains(where: { lower.contains($0) }) {
                return rule.category
            }
        }
        return "other"
    }
}
