import Foundation
import SwiftData

@MainActor
enum NotificationImportService {
    static func handle(
        bank: Bank,
        title: String?,
        subtitle: String?,
        body: String?,
        date: Date?,
        container: ModelContainer = AppModelContainer.shared
    ) -> String {
        let context = container.mainContext
        let payload = NotificationPayload(
            bank: bank,
            title: title,
            subtitle: subtitle,
            body: body,
            date: date,
            receivedAt: Date()
        )

        guard let parser = BankParserRegistry.parser(for: bank),
              let parsed = parser.parse(payload) else {
            recordLog(
                bank: bank,
                title: payload.title,
                subtitle: payload.subtitle,
                body: payload.body,
                outcome: .ignored,
                detail: "Không nhận diện được giao dịch",
                in: context
            )
            return "Bỏ qua thông báo không phải giao dịch \(bank.shortName)."
        }

        let dedupeKey = DedupeKeyBuilder.make(for: parsed)

        do {
            let key = dedupeKey
            var descriptor = FetchDescriptor<Transaction>(
                predicate: #Predicate<Transaction> { transaction in
                    transaction.dedupeKey == key
                }
            )
            descriptor.fetchLimit = 1

            if let existing = try context.fetch(descriptor).first {
                recordLog(
                    bank: bank,
                    title: payload.title,
                    subtitle: payload.subtitle,
                    body: payload.body,
                    outcome: .duplicate,
                    detail: "Đã có giao dịch \(Formatters.vnd(existing.amount)) lúc \(Formatters.logTimestamp.string(from: existing.occurredAt))",
                    in: context
                )
                return "Giao dịch đã được lưu trước đó."
            }

            let transaction = Transaction(
                bank: parsed.bank,
                direction: parsed.direction,
                amount: parsed.amount,
                balanceAfter: parsed.balanceAfter,
                accountMasked: parsed.accountMasked,
                note: parsed.note,
                occurredAt: parsed.occurredAt,
                category: TransactionCategory.suggested(for: parsed.note),
                source: .notification,
                dedupeKey: dedupeKey,
                rawNotification: parsed.rawNotification
            )
            context.insert(transaction)
            try context.save()

            let kind = parsed.direction == .debit ? "chi tiêu" : "thu nhập"
            let detail = "\(parsed.direction == .debit ? "Chi tiêu" : "Thu nhập") \(Formatters.vnd(parsed.amount))"
            recordLog(
                bank: bank,
                title: payload.title,
                subtitle: payload.subtitle,
                body: payload.body,
                outcome: .saved,
                detail: detail,
                in: context
            )
            return "Đã lưu \(kind) \(Formatters.vnd(parsed.amount)) từ \(bank.shortName)."
        } catch {
            recordLog(
                bank: bank,
                title: payload.title,
                subtitle: payload.subtitle,
                body: payload.body,
                outcome: .failed,
                detail: error.localizedDescription,
                in: context
            )
            return "Không thể lưu giao dịch: \(error.localizedDescription)"
        }
    }

    private static func recordLog(
        bank: Bank,
        title: String,
        subtitle: String,
        body: String,
        outcome: ImportOutcome,
        detail: String,
        in context: ModelContext
    ) {
        let log = ImportLog(
            bank: bank,
            title: title,
            subtitle: subtitle,
            bodyText: body,
            outcome: outcome,
            detail: detail
        )
        context.insert(log)
        try? context.save()
        pruneLogs(in: context)
    }

    private static func pruneLogs(in context: ModelContext) {
        var descriptor = FetchDescriptor<ImportLog>(
            sortBy: [SortDescriptor(\ImportLog.timestamp, order: .reverse)]
        )
        descriptor.fetchLimit = 101

        guard let logs = try? context.fetch(descriptor), logs.count > 100 else {
            return
        }

        for log in logs.dropFirst(100) {
            context.delete(log)
        }
        try? context.save()
    }
}
