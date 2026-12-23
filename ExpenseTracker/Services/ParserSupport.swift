import Foundation

enum ParserSupport {
    struct AmountInfo {
        let direction: TransactionDirection
        let amount: Decimal
    }

    static func amountInfo(from text: String) -> AmountInfo? {
        if let signed = signedAmount(from: text) {
            return signed
        }
        return fallbackAmount(from: text)
    }

    static func balance(from text: String) -> Decimal? {
        let pattern = #"(?:Số dư|So du|SD)(?:[ \t]+khả dụng|[ \t]+kha dung)?[ \t]*[:\-]?[ \t]*(?:VND|₫|đ|d)?[ \t]*([0-9][0-9., \t]*[0-9])"#
        guard let groups = firstMatch(in: text, pattern: pattern),
              groups.count > 1,
              let value = AmountParser.parse(groups[1]),
              value >= 0 else {
            return nil
        }
        return value
    }

    static func account(from text: String) -> String? {
        let pattern = #"(?:Tài khoản|Tai khoan|TK)[ \t]*[:\-]?[ \t]*([0-9*•][0-9*• \t]*)"#
        guard let groups = firstMatch(in: text, pattern: pattern),
              groups.count > 1 else {
            return nil
        }
        return maskAccount(groups[1])
    }

    static func maskAccount(_ raw: String) -> String? {
        let cleaned = raw.filter { $0.isNumber || $0 == "*" || $0 == "•" }
        guard !cleaned.isEmpty else { return nil }

        if cleaned.contains("*") || cleaned.contains("•") {
            return cleaned
        }

        let digits = cleaned.filter { $0.isNumber }
        if digits.count > 4 {
            return "••••" + String(digits.suffix(4))
        }
        return cleaned
    }

    static func note(from text: String) -> String {
        let ignoredNames: Set<String> = ["techcombank", "vpbank", "vpbank neo", "so chi tieu"]
        var notes: [String] = []

        for rawLine in text.components(separatedBy: .newlines) {
            let line = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !line.isEmpty else { continue }

            let folded = foldedForMatching(line)

            if folded.hasPrefix("so du") || folded.hasPrefix("tai khoan") {
                continue
            }
            if folded.hasPrefix("tk ") || folded.hasPrefix("tk:") || folded.hasPrefix("sd ") || folded.hasPrefix("sd:") {
                continue
            }
            if line.hasPrefix("-") || line.hasPrefix("+") {
                continue
            }
            if ignoredNames.contains(folded) || folded == "thanh cong" {
                continue
            }

            notes.append(line)
        }

        return notes.joined(separator: " • ")
    }

    static func foldedForMatching(_ text: String) -> String {
        text
            .folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "vi_VN"))
            .lowercased()
            .replacingOccurrences(of: "đ", with: "d")
            .replacingOccurrences(of: "Đ", with: "d")
    }

    static func firstMatch(in text: String, pattern: String) -> [String]? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) else {
            return nil
        }

        let fullRange = NSRange(text.startIndex..<text.endIndex, in: text)
        guard let match = regex.firstMatch(in: text, options: [], range: fullRange) else {
            return nil
        }

        return (0..<match.numberOfRanges).map { index in
            let range = match.range(at: index)
            guard range.location != NSNotFound, let swiftRange = Range(range, in: text) else {
                return ""
            }
            return String(text[swiftRange])
        }
    }

    private static func signedAmount(from text: String) -> AmountInfo? {
        let pattern = #"(?m)^[ \t]*([+-])[ \t]*(?:VND|₫|đ|d)?[ \t]*([0-9][0-9., \t]*[0-9])[ \t]*(?:VND|₫|đ|d)?[ \t]*$"#
        guard let groups = firstMatch(in: text, pattern: pattern),
              groups.count > 2,
              let amount = AmountParser.parse(groups[2]),
              amount > 0 else {
            return nil
        }

        let direction: TransactionDirection = groups[1] == "-" ? .debit : .credit
        return AmountInfo(direction: direction, amount: amount)
    }

    private static func fallbackAmount(from text: String) -> AmountInfo? {
        let normalized = foldedForMatching(text)
        let creditCues = ["ghi co", "nhan tien", "hoan tien", "cong tien", "tien vao"]
        let debitCues = ["ghi no", "chuyen", "thanh toan", "chi tieu", "mua hang", "tru tien", "bi tru", "rut tien"]

        let hasCreditCue = creditCues.contains { normalized.contains($0) }
        let hasDebitCue = debitCues.contains { normalized.contains($0) }

        let direction: TransactionDirection
        if hasDebitCue && !hasCreditCue {
            direction = .debit
        } else if hasCreditCue && !hasDebitCue {
            direction = .credit
        } else {
            return nil
        }

        let filteredText = text
            .components(separatedBy: .newlines)
            .filter { line in
                let foldedLine = foldedForMatching(line)
                return !foldedLine.contains("so du") && !foldedLine.contains("tai khoan") && !foldedLine.contains("tk:")
            }
            .joined(separator: "\n")

        let patterns = [
            #"([0-9][0-9., \t]*[0-9])[ \t]*(?:VND|₫|đ)"#,
            #"(?:VND|₫|đ)[ \t]*([0-9][0-9., \t]*[0-9])"#
        ]

        for pattern in patterns {
            guard let groups = firstMatch(in: filteredText, pattern: pattern),
                  groups.count > 1,
                  let amount = AmountParser.parse(groups[1]),
                  amount > 0 else {
                continue
            }
            return AmountInfo(direction: direction, amount: amount)
        }

        return nil
    }
}
