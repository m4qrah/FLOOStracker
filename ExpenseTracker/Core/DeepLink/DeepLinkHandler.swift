import Foundation

// MARK: - Supported routes
enum DeepLink {
    case addTransaction(smsText: String)
    case unknown
}

final class DeepLinkHandler {

    // MARK: - Singleton
    static let shared = DeepLinkHandler()
    private init() {}

    // MARK: - Dependencies
    private let transactionService = TransactionService.shared

    // MARK: - Public entry point
    @discardableResult
    func handle(url: URL) -> Bool {
        let link = parse(url: url)

        switch link {
        case .addTransaction(let smsText):
            print("🔗 DeepLink received SMS (\(smsText.count) chars)")
            transactionService.handleIncomingSMS(smsText)
            return true

        case .unknown:
            print("⚠️ DeepLink: unrecognised URL — \(url.absoluteString)")
            return false
        }
    }

    // MARK: - Parsing
    private func parse(url: URL) -> DeepLink {
        guard
            url.scheme?.lowercased() == "expensetracker",
            let host = url.host?.lowercased()
        else { return .unknown }

        switch host {
        case "add":
            guard let text = extractText(from: url), !text.isEmpty else {
                print("⚠️ DeepLink: 'add' route missing or empty 'text' param")
                return .unknown
            }
            return .addTransaction(smsText: text)
        default:
            return .unknown
        }
    }

    // MARK: - Text extraction + decoding
    private func extractText(from url: URL) -> String? {
        guard
            let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
            let queryItems = components.queryItems,
            let textItem   = queryItems.first(where: { $0.name.lowercased() == "text" }),
            let raw        = textItem.value
        else { return nil }

        // URLComponents already percent-decodes; we just fix literal \n from Shortcuts
        return raw
            .replacingOccurrences(of: "\\n", with: "\n")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
