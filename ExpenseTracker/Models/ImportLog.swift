import Foundation
import SwiftData

enum ImportOutcome: String, Codable, Hashable {
    case saved = "saved"
    case duplicate = "duplicate"
    case ignored = "ignored"
    case failed = "failed"

    var displayName: String {
        switch self {
        case .saved:
            return "Đã lưu"
        case .duplicate:
            return "Trùng"
        case .ignored:
            return "Bỏ qua"
        case .failed:
            return "Lỗi"
        }
    }
}

@Model
final class ImportLog {
    var id: UUID
    var timestamp: Date
    var bankRawValue: String
    var title: String
    var subtitle: String
    var bodyText: String
    var outcomeRawValue: String
    var detail: String

    init(
        id: UUID = UUID(),
        timestamp: Date = Date(),
        bank: Bank,
        title: String,
        subtitle: String,
        bodyText: String,
        outcome: ImportOutcome,
        detail: String
    ) {
        self.id = id
        self.timestamp = timestamp
        self.bankRawValue = bank.rawValue
        self.title = title
        self.subtitle = subtitle
        self.bodyText = bodyText
        self.outcomeRawValue = outcome.rawValue
        self.detail = detail
    }

    var bank: Bank {
        Bank(rawValue: bankRawValue) ?? .manual
    }

    var outcome: ImportOutcome {
        ImportOutcome(rawValue: outcomeRawValue) ?? .failed
    }
}
