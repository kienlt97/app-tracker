import Foundation

struct ParsedTransaction {
    let bank: Bank
    let direction: TransactionDirection
    let amount: Decimal
    let balanceAfter: Decimal?
    let accountMasked: String?
    let note: String
    let occurredAt: Date
    let rawNotification: String
}

protocol BankNotificationParser {
    var bank: Bank { get }
    func parse(_ payload: NotificationPayload) -> ParsedTransaction?
}

enum BankParserRegistry {
    static func parser(for bank: Bank) -> (any BankNotificationParser)? {
        switch bank {
        case .techcombank:
            return TechcombankParser()
        case .vpbank:
            return VPBankParser()
        case .manual:
            return nil
        }
    }
}
