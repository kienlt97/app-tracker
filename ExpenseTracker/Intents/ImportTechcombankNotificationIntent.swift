import AppIntents
import Foundation

struct ImportTechcombankNotificationIntent: AppIntent {
    static var title: LocalizedStringResource = "Nhập giao dịch Techcombank"
    static var description: IntentDescription = IntentDescription("Lưu giao dịch Techcombank từ nội dung thông báo do Shortcuts chuyển vào.")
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
                bank: .techcombank,
                title: title,
                subtitle: subtitle,
                body: body,
                date: date
            )
        }

        return .result(dialog: "\(message)")
    }
}
