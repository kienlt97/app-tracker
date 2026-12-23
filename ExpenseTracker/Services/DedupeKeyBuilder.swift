import CryptoKit
import Foundation

enum DedupeKeyBuilder {
    static func make(for parsed: ParsedTransaction) -> String {
        let minuteBucket = Int(parsed.occurredAt.timeIntervalSince1970 / 60.0)
        let amount = NSDecimalNumber(decimal: parsed.amount).stringValue
        let balance = parsed.balanceAfter.map { NSDecimalNumber(decimal: $0).stringValue } ?? "-"
        let account = parsed.accountMasked ?? "-"
        let note = parsed.note
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .lowercased()

        let raw = [
            parsed.bank.rawValue,
            parsed.direction.rawValue,
            amount,
            balance,
            account,
            String(minuteBucket),
            note
        ].joined(separator: "|")

        let digest = SHA256.hash(data: Data(raw.utf8))
        return digest.map { String(format: "%02x", $0) }.joined()
    }
}
