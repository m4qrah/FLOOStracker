import SwiftUI

struct TransactionRowView: View {

    let transaction: TransactionEntity

    var body: some View {
        HStack(alignment: .center, spacing: DS.Space.md) {
            categoryIcon
            details
            Spacer()
            amountBadge
        }
        .padding(DS.Space.md)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.card)
                .fill(DS.Color.card)
        )
    }

    // MARK: - Category icon
    private var categoryIcon: some View {
        ZStack {
            Circle()
                .fill(categoryColor.opacity(0.15))
                .frame(width: 44, height: 44)
            Image(systemName: categorySymbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(categoryColor)
        }
    }

    // MARK: - Details
    private var details: some View {
        VStack(alignment: .leading, spacing: DS.Space.xs) {
            Text(transaction.merchant ?? "—")
                .font(.system(.body, design: .rounded).weight(.semibold))
                .foregroundStyle(DS.Color.ink)
                .lineLimit(1)

            HStack(spacing: DS.Space.xs) {
                Text(formattedDate)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(DS.Color.inkLight)
                Text("·")
                    .foregroundStyle(DS.Color.inkLight)
                Text(transaction.accountType ?? "daily")
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(DS.Color.inkLight)
            }
        }
    }

    // MARK: - Amount
    private var amountBadge: some View {
        Text(String(format: "%.2f ﷼", transaction.amount))
            .font(.system(.subheadline, design: .rounded).weight(.bold))
            .foregroundStyle(DS.Color.gold)
            .multilineTextAlignment(.trailing)
    }

    // MARK: - Helpers
    private var formattedDate: String {
        guard let date = transaction.date else { return "—" }
        let f = DateFormatter()
        f.locale    = Locale(identifier: "ar_SA")
        f.dateStyle = .short
        f.timeStyle = .none
        return f.string(from: date)
    }

    var categorySymbol: String {
        switch transaction.category {
        case "food":          return "fork.knife"
        case "transport":     return "car.fill"
        case "shopping":      return "bag.fill"
        case "health":        return "heart.fill"
        case "utilities":     return "bolt.fill"
        case "entertainment": return "tv.fill"
        case "services":      return "sparkles"
        default:              return "square.grid.2x2.fill"
        }
    }

    var categoryColor: Color {
        switch transaction.category {
        case "food":          return .orange
        case "transport":     return .blue
        case "shopping":      return .purple
        case "health":        return .red
        case "utilities":     return .yellow
        case "entertainment": return .pink
        case "services":      return .teal
        default:              return .gray
        }
    }
}
