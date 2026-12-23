import Foundation
import SwiftUI

enum TransactionCategory: String, CaseIterable, Identifiable, Codable, Hashable {
    case food = "Ăn uống"
    case transport = "Di chuyển"
    case shopping = "Mua sắm"
    case bills = "Hóa đơn"
    case entertainment = "Giải trí"
    case health = "Sức khỏe"
    case education = "Giáo dục"
    case housing = "Nhà cửa"
    case other = "Khác"

    var id: String { rawValue }

    var displayName: String { rawValue }

    var systemImage: String {
        switch self {
        case .food:
            return "fork.knife"
        case .transport:
            return "car.fill"
        case .shopping:
            return "bag.fill"
        case .bills:
            return "bolt.fill"
        case .entertainment:
            return "gamecontroller.fill"
        case .health:
            return "cross.case.fill"
        case .education:
            return "book.fill"
        case .housing:
            return "house.fill"
        case .other:
            return "ellipsis.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .food:
            return .orange
        case .transport:
            return .blue
        case .shopping:
            return .pink
        case .bills:
            return .yellow
        case .entertainment:
            return .purple
        case .health:
            return .red
        case .education:
            return .indigo
        case .housing:
            return .teal
        case .other:
            return .gray
        }
    }

    static func suggested(for note: String) -> TransactionCategory {
        let normalized = note
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "vi_VN"))
            .lowercased()
            .replacingOccurrences(of: "đ", with: "d")

        let rules: [(TransactionCategory, [String])] = [
            (.food, ["cafe", "coffee", "quan an", "nha hang", "restaurant", "food", "grabfood", "shopeefood", "beamin"]),
            (.transport, ["grab", "taxi", "xang", "petrol", "ve xe", "gui xe", "parking", "be "]),
            (.shopping, ["shopee", "lazada", "tiki", "sieu thi", "vinmart", "coop", "mua sam", "lotte", "big c"]),
            (.bills, ["evn", "dien luc", "tien dien", "tien nuoc", "internet", "wifi", "fpt", "viettel", "hoa don"]),
            (.entertainment, ["cgv", "phim", "game", "netflix", "spotify", "youtube"]),
            (.health, ["benh vien", "nha thuoc", "pharmacy", "kham benh", "thuoc"]),
            (.education, ["hoc phi", "sach", "khoa hoc", "giao duc"]),
            (.housing, ["tien nha", "chung cu", "nha o", "sua chua nha"])
        ]

        for (category, keywords) in rules where keywords.contains(where: { normalized.contains($0) }) {
            return category
        }

        return .other
    }
}
