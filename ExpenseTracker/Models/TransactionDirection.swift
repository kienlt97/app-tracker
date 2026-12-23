import Foundation

enum TransactionDirection: String, CaseIterable, Identifiable, Codable, Hashable {
    case debit = "debit"
    case credit = "credit"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .debit:
            return "Chi tiêu"
        case .credit:
            return "Thu nhập"
        }
    }

    var sign: String {
        switch self {
        case .debit:
            return "-"
        case .credit:
            return "+"
        }
    }
}
