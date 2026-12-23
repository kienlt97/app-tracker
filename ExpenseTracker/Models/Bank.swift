import Foundation

enum Bank: String, CaseIterable, Identifiable, Codable, Hashable {
    case techcombank = "Techcombank"
    case vpbank = "VPBank NEO"
    case manual = "Nhập tay"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var shortName: String {
        switch self {
        case .techcombank:
            return "Techcombank"
        case .vpbank:
            return "VPBank"
        case .manual:
            return "Nhập tay"
        }
    }

    var systemImage: String {
        switch self {
        case .techcombank:
            return "building.columns.fill"
        case .vpbank:
            return "creditcard.fill"
        case .manual:
            return "square.and.pencil"
        }
    }
}
