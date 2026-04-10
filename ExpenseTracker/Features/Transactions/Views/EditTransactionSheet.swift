import SwiftUI

struct EditTransactionSheet: View {

    let transaction: TransactionEntity

    @EnvironmentObject private var viewModel: TransactionViewModel
    @Environment(\.dismiss) private var dismiss
    @StateObject private var formState = TransactionFormState()

    var body: some View {
        TransactionFormView(
            state: formState,
            title: "تعديل العملية",
            onSave: save,
            onCancel: { dismiss() }
        )
        .onAppear { formState.load(from: transaction) }
    }

    private func save() {
        guard formState.isValid, let amount = formState.amountDouble else { return }
        viewModel.updateTransaction(
            transaction,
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
