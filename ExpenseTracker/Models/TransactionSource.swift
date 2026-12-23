import Foundation

enum TransactionSource: String, CaseIterable, Identifiable, Codable, Hashable {
    case notification = "notification"
    case manual = "manual"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .notification:
            return "Thông báo"
        case .manual:
            return "Nhập tay"
        }
    }
}
