import Foundation

struct NotificationPayload {
    let bank: Bank
    let title: String
    let subtitle: String
    let body: String
    let date: Date?
    let receivedAt: Date

    init(
        bank: Bank,
        title: String? = nil,
        subtitle: String? = nil,
        body: String? = nil,
        date: Date? = nil,
        receivedAt: Date = Date()
    ) {
        self.bank = bank
        self.title = title ?? ""
        self.subtitle = subtitle ?? ""
        self.body = body ?? ""
        self.date = date
        self.receivedAt = receivedAt
    }

    var combinedText: String {
        [title, subtitle, body]
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }
}
