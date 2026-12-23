import SwiftData
import SwiftUI

struct TransactionEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    private let transaction: Transaction?
    @State private var draft: TransactionDraft
    @State private var errorMessage: String?

    init(transaction: Transaction? = nil) {
        self.transaction = transaction
        _draft = State(initialValue: TransactionDraft(transaction: transaction))
    }

    var body: some View {
        Form {
            Section("Giao dịch") {
                TextField("Số tiền", text: $draft.amountText)
                    .keyboardType(.decimalPad)

                Picker("Loại", selection: $draft.direction) {
                    ForEach(TransactionDirection.allCases) { direction in
                        Text(direction.displayName).tag(direction)
                    }
                }
                .pickerStyle(.segmented)

                Picker("Ngân hàng", selection: $draft.bank) {
                    ForEach(Bank.allCases) { bank in
                        Text(bank.displayName).tag(bank)
                    }
                }

                DatePicker(
                    "Thời gian",
                    selection: $draft.occurredAt,
                    displayedComponents: [.date, .hourAndMinute]
                )
            }

            Section("Phân loại") {
                Picker("Danh mục", selection: $draft.category) {
                    ForEach(TransactionCategory.allCases) { category in
                        Label(category.displayName, systemImage: category.systemImage)
                            .tag(category)
                    }
                }

                TextField("Ghi chú", text: $draft.note, axis: .vertical)
                    .lineLimit(1...4)
            }

            Section("Tùy chọn") {
                TextField("Số dư sau giao dịch", text: $draft.balanceText)
                    .keyboardType(.decimalPad)

                TextField("Tài khoản (che)", text: $draft.accountMasked)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
            }

            if transaction != nil {
                Section {
                    Button(role: .destructive) {
                        deleteTransaction()
                    } label: {
                        Label("Xoá giao dịch", systemImage: "trash")
                    }
                }
            }
        }
        .navigationTitle(transaction == nil ? "Thêm giao dịch" : "Sửa giao dịch")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if transaction == nil {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Huỷ") {
                        dismiss()
                    }
                }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Lưu") {
                    save()
                }
                .fontWeight(.semibold)
            }
        }
        .alert("Không thể lưu", isPresented: alertBinding) {
            Button("OK", role: .cancel) {}
        } message: {
            Text(errorMessage ?? "")
        }
    }

    private var alertBinding: Binding<Bool> {
        Binding(
            get: { errorMessage != nil },
            set: { newValue in
                if !newValue {
                    errorMessage = nil
                }
            }
        )
    }

    private func save() {
        let amountText = draft.amountText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let amount = AmountParser.parse(amountText), amount > 0 else {
            errorMessage = "Số tiền không hợp lệ."
            return
        }

        let balanceText = draft.balanceText.trimmingCharacters(in: .whitespacesAndNewlines)
        var balance: Decimal?
        if !balanceText.isEmpty {
            guard let parsedBalance = AmountParser.parse(balanceText), parsedBalance >= 0 else {
                errorMessage = "Số dư không hợp lệ."
                return
            }
            balance = parsedBalance
        }

        let trimmedNote = draft.note.trimmingCharacters(in: .whitespacesAndNewlines)
        let accountInput = draft.accountMasked.trimmingCharacters(in: .whitespacesAndNewlines)
        let account: String? = accountInput.isEmpty ? nil : ParserSupport.maskAccount(accountInput)

        if let transaction {
            transaction.amount = amount
            transaction.direction = draft.direction
            transaction.bank = draft.bank
            transaction.category = draft.category
            transaction.note = trimmedNote
            transaction.occurredAt = draft.occurredAt
            transaction.balanceAfter = balance
            transaction.accountMasked = account
        } else {
            let newTransaction = Transaction(
                bank: draft.bank,
                direction: draft.direction,
                amount: amount,
                balanceAfter: balance,
                accountMasked: account,
                note: trimmedNote,
                occurredAt: draft.occurredAt,
                category: draft.category,
                source: .manual
            )
            modelContext.insert(newTransaction)
        }

        do {
            try modelContext.save()
            dismiss()
        } catch {
            errorMessage = "Không thể lưu: \(error.localizedDescription)"
        }
    }

    private func deleteTransaction() {
        guard let transaction else { return }
        modelContext.delete(transaction)
        try? modelContext.save()
        dismiss()
    }
}

private struct TransactionDraft {
    var amountText: String
    var bank: Bank
    var direction: TransactionDirection
    var category: TransactionCategory
    var note: String
    var accountMasked: String
    var balanceText: String
    var occurredAt: Date

    init(transaction: Transaction?) {
        if let transaction {
            self.amountText = NSDecimalNumber(decimal: transaction.amount).stringValue
            self.bank = transaction.bank
            self.direction = transaction.direction
            self.category = transaction.category
            self.note = transaction.note
            self.accountMasked = transaction.accountMasked ?? ""
            self.balanceText = transaction.balanceAfter.map { NSDecimalNumber(decimal: $0).stringValue } ?? ""
            self.occurredAt = transaction.occurredAt
        } else {
            self.amountText = ""
            self.bank = .manual
            self.direction = .debit
            self.category = .other
            self.note = ""
            self.accountMasked = ""
            self.balanceText = ""
            self.occurredAt = Date()
        }
    }
}
