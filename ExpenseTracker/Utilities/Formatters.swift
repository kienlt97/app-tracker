import Foundation

enum Formatters {
    private static let decimalFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        formatter.minimumFractionDigits = 0
        formatter.usesGroupingSeparator = true
        formatter.groupingSeparator = "."
        formatter.decimalSeparator = ","
        return formatter
    }()

    static let dayHeader: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "EEEE, dd/MM/yyyy"
        return formatter
    }()

    static let time: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "HH:mm"
        return formatter
    }()

    static let logTimestamp: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "vi_VN")
        formatter.dateFormat = "dd/MM HH:mm:ss"
        return formatter
    }()

    static func vnd(_ amount: Decimal) -> String {
        let number = NSDecimalNumber(decimal: amount)
        let formatted = decimalFormatter.string(from: number) ?? number.stringValue
        return "\(formatted) ₫"
    }

    static func compactVND(_ value: Double) -> String {
        let absolute = abs(value)
        if absolute >= 1_000_000_000 {
            return String(format: "%.1ftỷ", absolute / 1_000_000_000)
        }
        if absolute >= 1_000_000 {
            return String(format: "%.1ftr", absolute / 1_000_000)
        }
        if absolute >= 1_000 {
            return String(format: "%.0fk", absolute / 1_000)
        }
        return String(format: "%.0f", absolute)
    }

    static func monthTitle(_ date: Date) -> String {
        let components = Calendar.current.dateComponents([.month, .year], from: date)
        return "Tháng \(components.month ?? 1), \(components.year ?? 0)"
    }

    static func dayTitle(_ date: Date) -> String {
        let text = dayHeader.string(from: date)
        guard let first = text.first else { return text }
        return first.uppercased() + String(text.dropFirst())
    }

    static func percent(_ ratio: Double) -> String {
        let percentage = ratio * 100
        let sign = percentage > 0 ? "+" : ""
        return "\(sign)\(String(format: "%.0f", percentage))%"
    }
}
