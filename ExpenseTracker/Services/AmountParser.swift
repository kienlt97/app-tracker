import Foundation

enum AmountParser {
    static func parse(_ raw: String) -> Decimal? {
        var text = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        text = text.replacingOccurrences(of: "VND", with: "", options: [.caseInsensitive])
        text = text.replacingOccurrences(of: "₫", with: "")
        text = text.replacingOccurrences(of: "đ", with: "", options: [.caseInsensitive])
        text = text.replacingOccurrences(of: " ", with: "")
        text = text.replacingOccurrences(of: "\u{00A0}", with: "")
        text = text.replacingOccurrences(of: "\t", with: "")
        text = text.filter { "0123456789.,-".contains($0) }

        guard !text.isEmpty else { return nil }

        var isNegative = false
        if text.hasPrefix("-") {
            isNegative = true
            text.removeFirst()
        } else if text.hasPrefix("+") {
            text.removeFirst()
        }

        while text.hasSuffix(".") {
            text.removeLast()
        }

        guard !text.isEmpty else { return nil }

        let normalized = normalizeSeparators(text)
        guard let value = Decimal(string: normalized, locale: Locale(identifier: "en_US_POSIX")) else {
            return nil
        }

        return isNegative ? -value : value
    }

    private static func normalizeSeparators(_ text: String) -> String {
        let dotCount = text.filter { $0 == "." }.count
        let commaCount = text.filter { $0 == "," }.count

        if dotCount > 0 && commaCount > 0 {
            guard let lastDot = text.lastIndex(of: "."), let lastComma = text.lastIndex(of: ",") else {
                return text
            }

            if lastComma > lastDot {
                return text
                    .replacingOccurrences(of: ".", with: "")
                    .replacingOccurrences(of: ",", with: ".")
            }

            return text.replacingOccurrences(of: ",", with: "")
        }

        if dotCount > 0 || commaCount > 0 {
            let separator: Character = dotCount > 0 ? "." : ","
            let separatorString = String(separator)
            let count = dotCount + commaCount

            if count > 1 {
                return text.replacingOccurrences(of: separatorString, with: "")
            }

            guard let index = text.firstIndex(of: separator) else { return text }
            let trailingCount = text[text.index(after: index)...].count

            if trailingCount == 3 {
                return text.replacingOccurrences(of: separatorString, with: "")
            }

            if trailingCount == 1 || trailingCount == 2 {
                return text.replacingOccurrences(of: separatorString, with: ".")
            }

            return text.replacingOccurrences(of: separatorString, with: "")
        }

        return text
    }
}
