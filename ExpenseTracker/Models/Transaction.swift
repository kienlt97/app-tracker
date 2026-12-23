import Foundation
import SwiftData

@Model
final class Transaction {
    var id: UUID
    var bankRawValue: String
    var directionRawValue: String
    var amount: Decimal
    var balanceAfter: Decimal?
    var accountMasked: String?
    var note: String
    var occurredAt: Date
    var createdAt: Date
    var categoryRawValue: String
    var sourceRawValue: String
    var dedupeKey: String
    var rawNotification: String

    init(
        id: UUID = UUID(),
        bank: Bank,
        direction: TransactionDirection,
        amount: Decimal,
        balanceAfter: Decimal? = nil,
        accountMasked: String? = nil,
        note: String = "",
        occurredAt: Date = Date(),
        createdAt: Date = Date(),
        category: TransactionCategory = .other,
        source: TransactionSource = .manual,
        dedupeKey: String = UUID().uuidString,
        rawNotification: String = ""
    ) {
        self.id = id
        self.bankRawValue = bank.rawValue
        self.directionRawValue = direction.rawValue
        self.amount = amount
        self.balanceAfter = balanceAfter
        self.accountMasked = accountMasked
        self.note = note
        self.occurredAt = occurredAt
        self.createdAt = createdAt
        self.categoryRawValue = category.rawValue
        self.sourceRawValue = source.rawValue
        self.dedupeKey = dedupeKey
        self.rawNotification = rawNotification
    }

    var bank: Bank {
        get { Bank(rawValue: bankRawValue) ?? .manual }
        set { bankRawValue = newValue.rawValue }
    }

    var direction: TransactionDirection {
        get { TransactionDirection(rawValue: directionRawValue) ?? .debit }
        set { directionRawValue = newValue.rawValue }
    }

    var category: TransactionCategory {
        get { TransactionCategory(rawValue: categoryRawValue) ?? .other }
        set { categoryRawValue = newValue.rawValue }
    }

    var source: TransactionSource {
        get { TransactionSource(rawValue: sourceRawValue) ?? .manual }
        set { sourceRawValue = newValue.rawValue }
    }

    var displayTitle: String {
        let trimmed = note.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Giao dịch \(bank.shortName)" : trimmed
    }
}
