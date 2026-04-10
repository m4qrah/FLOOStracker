import SwiftUI

struct AddTransactionSheet: View {

    @EnvironmentObject private var viewModel: TransactionViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var formState = TransactionFormState()

    var body: some View {
        TransactionFormView(
            state: formState,
            title: "إضافة عملية",
            onSave: save,
            onCancel: { dismiss() }
        )
    }

    private func save() {
        guard formState.isValid, let amount = formState.amountDouble else { return }
        viewModel.addTransaction(
            amount:      amount,
            merchant:    formState.merchant,
            date:        formState.date,
            bank:        formState.bank,
            accountType: formState.accountType,
            category:    formState.category,
            notes:       formState.notes.isEmpty ? nil : formState.notes
        )
        dismiss()
    }
}
