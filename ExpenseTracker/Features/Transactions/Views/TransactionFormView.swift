import SwiftUI

// MARK: - Form state (shared between Add and Edit)
final class TransactionFormState: ObservableObject {

    @Published var amount:      String      = ""
    @Published var merchant:    String      = ""
    @Published var category:    Category    = .other
    @Published var accountType: AccountType = .daily
    @Published var bank:        Bank        = .other
    @Published var notes:       String      = ""
    @Published var date:        Date        = Date()

    var isValid: Bool {
        !merchant.trimmingCharacters(in: .whitespaces).isEmpty && amountDouble != nil
    }

    var amountDouble: Double? {
        Double(amount.replacingOccurrences(of: ",", with: "."))
    }

    func load(from entity: TransactionEntity) {
        amount      = String(format: "%.2f", entity.amount)
        merchant    = entity.merchant    ?? ""
        notes       = entity.notes       ?? ""
        date        = entity.date        ?? Date()
        category    = Category(rawValue:    entity.category    ?? "") ?? .other
        accountType = AccountType(rawValue: entity.accountType ?? "") ?? .daily
        bank        = Bank(rawValue:        entity.bank        ?? "") ?? .other
    }
}

// MARK: - Shared form view
struct TransactionFormView: View {

    @ObservedObject var state: TransactionFormState
    let title:    String
    let onSave:   () -> Void
    let onCancel: () -> Void

    var body: some View {
        NavigationStack {
            Form {
                amountSection
                merchantSection
                classificationSection
                notesSection
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .environment(\.layoutDirection, .rightToLeft)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("إلغاء", action: onCancel).tint(.secondary)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("حفظ", action: onSave)
                        .tint(DS.Color.gold)
                        .fontWeight(.semibold)
                        .disabled(!state.isValid)
                }
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    // MARK: - Amount section
    private var amountSection: some View {
        Section {
            HStack {
                TextField("0.00", text: $state.amount)
                    .keyboardType(.decimalPad)
                    .font(.system(size: 28, weight: .bold, design: .rounded))
                    .foregroundStyle(DS.Color.gold)
                    .multilineTextAlignment(.trailing)
                Text("ريال")
                    .font(.system(.title3, design: .rounded))
                    .foregroundStyle(.secondary)
            }
            .padding(.vertical, DS.Space.sm)

            DatePicker("التاريخ", selection: $state.date, displayedComponents: [.date, .hourAndMinute])
        } header: {
            Label("المبلغ", systemImage: "creditcard")
        }
    }

    // MARK: - Merchant section
    private var merchantSection: some View {
        Section {
            TextField("اسم المتجر", text: $state.merchant)
                .multilineTextAlignment(.trailing)
            Picker("البنك", selection: $state.bank) {
                ForEach(Bank.allCases) { bank in
                    Text(bank.displayName).tag(bank)
                }
            }
        } header: {
            Label("المتجر", systemImage: "storefront")
        }
    }

    // MARK: - Classification section
    private var classificationSection: some View {
        Section {
            Picker("التصنيف", selection: $state.category) {
                ForEach(Category.allCases) { cat in
                    Label(cat.arabicLabel, systemImage: cat.systemIcon).tag(cat)
                }
            }
            .pickerStyle(.navigationLink)

            Picker("نوع الحساب", selection: $state.accountType) {
                ForEach(AccountType.allCases) { type in
                    Text(type.arabicLabel).tag(type)
                }
            }
            .pickerStyle(.segmented)
        } header: {
            Label("التصنيف", systemImage: "tag")
        }
    }

    // MARK: - Notes section
    private var notesSection: some View {
        Section {
            TextField("ملاحظات اختيارية...", text: $state.notes, axis: .vertical)
                .lineLimit(3...6)
                .multilineTextAlignment(.trailing)
        } header: {
            Label("ملاحظات", systemImage: "note.text")
        }
    }
}
