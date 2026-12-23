import Foundation

struct TechcombankParser: BankNotificationParser {
    let bank: Bank = .techcombank

    func parse(_ payload: NotificationPayload) -> ParsedTransaction? {
        let text = payload.combinedText
        guard !text.isEmpty,
              let amountInfo = ParserSupport.amountInfo(from: text) else {
            return nil
        }

        let balance = ParserSupport.balance(from: text)
        let account = ParserSupport.account(from: text)

        guard balance != nil || account != nil else {
            return nil
        }

        return ParsedTransaction(
            bank: .techcombank,
            direction: amountInfo.direction,
            amount: amountInfo.amount,
            balanceAfter: balance,
            accountMasked: account,
            note: ParserSupport.note(from: text),
            occurredAt: payload.date ?? payload.receivedAt,
            rawNotification: text
        )
    }
}
