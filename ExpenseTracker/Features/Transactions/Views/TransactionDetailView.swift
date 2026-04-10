import SwiftUI
import MapKit

struct TransactionDetailView: View {

    let transaction: TransactionEntity

    @EnvironmentObject private var viewModel: TransactionViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var showEditSheet   = false
    @State private var showDeleteAlert = false

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: DS.Space.md) {
                amountHero
                infoCard
                if hasLocation { mapsButton }
                notesCard
                actionButtons
            }
            .padding(DS.Space.md)
            .padding(.bottom, DS.Space.xl)
        }
        .background(DS.Color.bg.ignoresSafeArea())
        .navigationTitle(transaction.merchant ?? "تفاصيل العملية")
        .navigationBarTitleDisplayMode(.inline)
        .environment(\.layoutDirection, .rightToLeft)
        .sheet(isPresented: $showEditSheet) {
            EditTransactionSheet(transaction: transaction)
                .environmentObject(viewModel)
        }
        .alert("حذف العملية", isPresented: $showDeleteAlert) {
            Button("حذف", role: .destructive) {
                viewModel.delete(transaction)
                dismiss()
            }
            Button("إلغاء", role: .cancel) {}
        } message: {
            Text("هل أنت متأكد من حذف هذه العملية؟ لا يمكن التراجع.")
        }
    }

    // MARK: - Amount hero
    private var amountHero: some View {
        VStack(spacing: DS.Space.sm) {
            ZStack {
                Circle()
                    .fill(categoryColor.opacity(0.12))
                    .frame(width: 72, height: 72)
                Image(systemName: categorySymbol)
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(categoryColor)
            }

            Text(String(format: "%.2f ﷼", transaction.amount))
                .font(.system(size: 42, weight: .bold, design: .rounded))
                .foregroundStyle(DS.Color.gold)

            Text(transaction.merchant ?? "—")
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .foregroundStyle(.primary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, DS.Space.lg)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.card)
                .fill(DS.Color.card)
                .shadow(color: .black.opacity(0.05), radius: 12, x: 0, y: 4)
        )
    }

    // MARK: - Info card
    private var infoCard: some View {
        VStack(spacing: 0) {
            DetailRow(label: "التاريخ",    value: formattedDate,    icon: "calendar")
            Divider().padding(.leading, 44)
            DetailRow(label: "البنك",      value: bankLabel,        icon: "building.columns")
            Divider().padding(.leading, 44)
            DetailRow(label: "نوع الحساب", value: accountTypeLabel, icon: "folder")
            Divider().padding(.leading, 44)
            DetailRow(label: "التصنيف",   value: categoryLabel,    icon: categorySymbol)
        }
        .background(RoundedRectangle(cornerRadius: DS.Radius.card).fill(DS.Color.card))
    }

    // MARK: - Notes
    @ViewBuilder
    private var notesCard: some View {
        if let notes = transaction.notes, !notes.isEmpty {
            VStack(alignment: .trailing, spacing: DS.Space.sm) {
                Label("ملاحظات", systemImage: "note.text")
                    .font(.system(.caption, design: .rounded).weight(.semibold))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .trailing)

                Text(notes)
                    .font(.system(.body, design: .rounded))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .multilineTextAlignment(.trailing)
            }
            .padding(DS.Space.md)
            .background(RoundedRectangle(cornerRadius: DS.Radius.card).fill(DS.Color.card))
        }
    }

    // MARK: - Maps button
    private var mapsButton: some View {
        Button { openInMaps() } label: {
            Label("فتح في الخرائط", systemImage: "map.fill")
                .font(.system(.body, design: .rounded).weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding()
                .background(RoundedRectangle(cornerRadius: DS.Radius.card).fill(Color.blue.opacity(0.1)))
                .foregroundStyle(.blue)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Action buttons
    private var actionButtons: some View {
        VStack(spacing: DS.Space.sm) {
            Button { showEditSheet = true } label: {
                Label("تعديل العملية", systemImage: "pencil")
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(RoundedRectangle(cornerRadius: DS.Radius.card).fill(DS.Color.gold.opacity(0.12)))
                    .foregroundStyle(DS.Color.gold)
            }
            .buttonStyle(.plain)

            Button(role: .destructive) { showDeleteAlert = true } label: {
                Label("حذف العملية", systemImage: "trash")
                    .font(.system(.body, design: .rounded).weight(.semibold))
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(RoundedRectangle(cornerRadius: DS.Radius.card).fill(Color.red.opacity(0.08)))
                    .foregroundStyle(.red)
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Helpers
    private var hasLocation: Bool { transaction.latitude != 0.0 || transaction.longitude != 0.0 }

    private func openInMaps() {
        let coordinate = CLLocationCoordinate2D(latitude: transaction.latitude, longitude: transaction.longitude)
        let placemark  = MKPlacemark(coordinate: coordinate)
        let mapItem    = MKMapItem(placemark: placemark)
        mapItem.name   = transaction.merchant
        mapItem.openInMaps(launchOptions: [MKLaunchOptionsDirectionsModeKey: MKLaunchOptionsDirectionsModeDriving])
    }

    private var formattedDate: String {
        guard let date = transaction.date else { return "—" }
        let f = DateFormatter()
        f.locale    = Locale(identifier: "ar_SA")
        f.dateStyle = .long
        f.timeStyle = .short
        return f.string(from: date)
    }

    private var bankLabel:        String { Bank(rawValue: transaction.bank ?? "")?.displayName ?? "—" }
    private var accountTypeLabel: String { AccountType(rawValue: transaction.accountType ?? "")?.arabicLabel ?? "—" }
    private var categoryLabel:    String { Category(rawValue: transaction.category ?? "")?.arabicLabel ?? "—" }

    private var categorySymbol: String {
        switch transaction.category {
        case "food": return "fork.knife"; case "transport": return "car.fill"
        case "shopping": return "bag.fill"; case "health": return "heart.fill"
        case "utilities": return "bolt.fill"; case "entertainment": return "tv.fill"
        case "services": return "sparkles"; default: return "square.grid.2x2.fill"
        }
    }

    private var categoryColor: Color {
        switch transaction.category {
        case "food": return .orange; case "transport": return .blue
        case "shopping": return .purple; case "health": return .red
        case "utilities": return .yellow; case "entertainment": return .pink
        case "services": return .teal; default: return .gray
        }
    }
}

// MARK: - Detail row
private struct DetailRow: View {
    let label: String
    let value: String
    let icon:  String

    var body: some View {
        HStack(spacing: DS.Space.md) {
            Text(value)
                .font(.system(.body, design: .rounded))
                .multilineTextAlignment(.trailing)
            Spacer()
            HStack(spacing: DS.Space.sm) {
                Text(label)
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(.secondary)
                Image(systemName: icon)
                    .font(.system(size: 14))
                    .foregroundStyle(.secondary)
                    .frame(width: 20)
            }
        }
        .padding(.horizontal, DS.Space.md)
        .padding(.vertical, 14)
    }
}
