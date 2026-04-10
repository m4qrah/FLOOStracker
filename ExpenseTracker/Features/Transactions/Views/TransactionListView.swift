import SwiftUI
import CoreData

struct TransactionListView: View {

    @StateObject private var viewModel = TransactionViewModel()
    @State private var selectedFilter: String? = nil
    @State private var showAddSheet = false

    private var filtered: [TransactionEntity] {
        guard let filter = selectedFilter else { return viewModel.transactions }
        return viewModel.transactions.filter { $0.accountType == filter }
    }

    private var filteredTotal: Double {
        filtered.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                DS.Color.bg.ignoresSafeArea()

                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: DS.Space.sm) {

                        SummaryHeaderView(
                            total: filteredTotal,
                            selectedFilter: $selectedFilter
                        )
                        .padding(.bottom, DS.Space.sm)

                        if filtered.isEmpty {
                            EmptyStateView()
                                .frame(minHeight: 300)
                        } else {
                            transactionList
                        }
                    }
                    .padding(.horizontal, DS.Space.md)
                    .padding(.bottom, DS.Space.xl)
                }
            }
            .navigationTitle("المعاملات")
            .navigationBarTitleDisplayMode(.large)
            .environment(\.layoutDirection, .rightToLeft)
            .toolbar { toolbarContent }
            .sheet(isPresented: $showAddSheet) {
                AddTransactionSheet()
                    .environmentObject(viewModel)
            }
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    // MARK: - Transaction list
    @ViewBuilder
    private var transactionList: some View {
        HStack {
            Text("\(filtered.count) عملية")
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.horizontal, DS.Space.xs)

        ForEach(filtered, id: \.id) { tx in
            NavigationLink {
                TransactionDetailView(transaction: tx)
                    .environmentObject(viewModel)
            } label: {
                TransactionRowView(transaction: tx)
            }
            .buttonStyle(.plain)
        }
        .animation(.spring(duration: 0.3), value: filtered.count)
    }

    // MARK: - Toolbar
    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .navigationBarLeading) {
            Button {
                viewModel.fetchTransactions()
            } label: {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 14, weight: .medium))
            }
            .tint(DS.Color.gold)
        }
        ToolbarItem(placement: .navigationBarTrailing) {
            Button {
                showAddSheet = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.system(size: 20))
            }
            .tint(DS.Color.gold)
        }
    }
}
