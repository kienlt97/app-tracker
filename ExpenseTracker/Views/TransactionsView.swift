import SwiftData
import SwiftUI

struct TransactionsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \Transaction.occurredAt, order: .reverse) private var transactions: [Transaction]
    @State private var searchText = ""
    @State private var showingAdd = false

    private var filteredTransactions: [Transaction] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty else { return transactions }

        return transactions.filter { transaction in
            transaction.note.localizedCaseInsensitiveContains(query) ||
                transaction.bank.displayName.localizedCaseInsensitiveContains(query) ||
                transaction.category.displayName.localizedCaseInsensitiveContains(query) ||
                (transaction.accountMasked?.localizedCaseInsensitiveContains(query) ?? false)
        }
    }

    private var sections: [TransactionDaySection] {
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredTransactions) { transaction in
            calendar.startOfDay(for: transaction.occurredAt)
        }

        return grouped.keys.sorted(by: >).map { date in
            TransactionDaySection(
                date: date,
                transactions: (grouped[date] ?? []).sorted { $0.occurredAt > $1.occurredAt }
            )
        }
    }

    var body: some View {
        NavigationStack {
            List {
                if filteredTransactions.isEmpty {
                    ContentUnavailableView {
                        Label("Chưa có giao dịch", systemImage: "tray")
                    } description: {
                        Text("Thêm giao dịch thủ công hoặc cấu hình Shortcuts để tự động nhập từ thông báo ngân hàng.")
                    } actions: {
                        Button("Thêm giao dịch") {
                            showingAdd = true
                        }
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                } else {
                    ForEach(sections) { section in
                        Section {
                            ForEach(section.transactions, id: \.id) { transaction in
                                NavigationLink {
                                    TransactionEditorView(transaction: transaction)
                                } label: {
                                    TransactionRowView(transaction: transaction)
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                                    Button(role: .destructive) {
                                        delete(transaction)
                                    } label: {
                                        Label("Xoá", systemImage: "trash")
                                    }
                                }
                            }
                        } header: {
                            Text(Formatters.dayTitle(section.date))
                        }
                    }
                }
            }
            .listStyle(.insetGrouped)
            .navigationTitle("Giao dịch")
            .searchable(text: $searchText, prompt: "Tìm theo ghi chú, ngân hàng, danh mục")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Thêm giao dịch")
                }
            }
            .sheet(isPresented: $showingAdd) {
                NavigationStack {
                    TransactionEditorView()
                }
            }
        }
    }

    private func delete(_ transaction: Transaction) {
        modelContext.delete(transaction)
        try? modelContext.save()
    }
}

private struct TransactionDaySection: Identifiable {
    let date: Date
    let transactions: [Transaction]

    var id: Date { date }
}
