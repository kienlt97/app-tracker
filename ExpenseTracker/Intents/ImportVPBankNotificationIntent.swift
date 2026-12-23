import AppIntents
import Foundation

struct ImportVPBankNotificationIntent: AppIntent {
    static var title: LocalizedStringResource = "Nhập giao dịch VPBank NEO"
    static var description: IntentDescription = IntentDescription("Lưu giao dịch VPBank NEO từ nội dung thông báo do Shortcuts chuyển vào.")
    static var openAppWhenRun: Bool = false

    @Parameter(title: "Title")
    var notificationTitle: String?

    @Parameter(title: "Subtitle")
    var notificationSubtitle: String?

    @Parameter(title: "Body")
    var notificationBody: String?

    @Parameter(title: "Thời gian thông báo")
    var notificationDate: Date?

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let title = notificationTitle
        let subtitle = notificationSubtitle
        let body = notificationBody
        let date = notificationDate

        let message = await MainActor.run {
            NotificationImportService.handle(
                bank: .vpbank,
                title: title,
                subtitle: subtitle,
                body: body,
                date: date
            )
        }

        return .result(dialog: "\(message)")
    }
}
