import SwiftUI

struct SummaryHeaderView: View {

    let total: Double
    @Binding var selectedFilter: String?

    private let filters: [(label: String, value: String?)] = [
        ("الكل",    nil),
        ("يومي",    "daily"),
        ("فواتير",  "bills"),
        ("مدخرات",  "savings")
    ]

    var body: some View {
        VStack(spacing: DS.Space.md) {
            totalCard
            filterChips
        }
        .padding(.horizontal, DS.Space.md)
        .padding(.top, DS.Space.md)
    }

    // MARK: - Total card
    private var totalCard: some View {
        VStack(spacing: DS.Space.xs) {
            Text("إجمالي الإنفاق")
                .font(.system(.subheadline, design: .rounded))
                .foregroundStyle(.secondary)

            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(String(format: "%.2f", total))
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Color.gold)
                    .contentTransition(.numericText())
                    .animation(.spring(duration: 0.4), value: total)

                Text("ريال")
                    .font(.system(.title3, design: .rounded).weight(.medium))
                    .foregroundStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.Space.lg)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.card)
                .fill(DS.Color.card)
                .shadow(color: .black.opacity(0.06), radius: 12, x: 0, y: 4)
        )
    }

    // MARK: - Filter chips
    private var filterChips: some View {
        HStack(spacing: DS.Space.sm) {
            Spacer()
            ForEach(filters, id: \.label) { filter in
                FilterChip(
                    label: filter.label,
                    isSelected: selectedFilter == filter.value
                ) {
                    withAnimation(.spring(duration: 0.25)) {
                        selectedFilter = filter.value
                    }
                }
            }
        }
    }
}

// MARK: - FilterChip
private struct FilterChip: View {
    let label:      String
    let isSelected: Bool
    let action:     () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.system(.subheadline, design: .rounded)
                    .weight(isSelected ? .semibold : .regular))
                .foregroundStyle(isSelected ? .white : DS.Color.ink)
                .padding(.horizontal, DS.Space.md)
                .padding(.vertical, DS.Space.sm)
                .background(
                    Capsule()
                        .fill(isSelected ? DS.Color.gold : DS.Color.card)
                        .shadow(
                            color: isSelected ? DS.Color.gold.opacity(0.35) : .clear,
                            radius: 6, x: 0, y: 3
                        )
                )
        }
        .buttonStyle(.plain)
    }
}
