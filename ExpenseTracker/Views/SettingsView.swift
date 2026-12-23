import SwiftData
import SwiftUI

struct SettingsView: View {
    @Environment(\.modelContext) private var modelContext
    @Query(sort: \ImportLog.timestamp, order: .reverse) private var logs: [ImportLog]
    @State private var showingClearConfirmation = false

    var body: some View {
        NavigationStack {
            List {
                Section("Bắt thông báo ngân hàng") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("1. Mở Shortcuts và tạo shortcut mới.")
                        Text("2. Trong editor, thêm trigger Notification (mục Automation).")
                        Text("3. Chọn app ngân hàng, tắt xác nhận trước khi chạy và bật trigger.")
                        Text("4. Thêm action của Sổ Chi Tiêu và gắn Title, Subtitle, Body, Date.")
                        Text("5. Để trống bộ lọc lúc đầu; app tự kiểm tra nội dung giao dịch.")
                        Link(destination: URL(string: "shortcuts://")!) {
                            Label("Mở Shortcuts", systemImage: "arrow.up.forward.app")
                        }
                        .padding(.top, 2)
                    }
                    .font(.subheadline)
                    .padding(.vertical, 4)
                }

                Section("Techcombank") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Trigger: App Techcombank")
                        Text("Action: Nhập giao dịch Techcombank")
                        Text("Mapping: Title → Title • Subtitle → Subtitle • Body → Body • Date → Thời gian thông báo")
                            .foregroundStyle(.secondary)
                        Text("Mẫu: - VND 2,000 / Tài khoản: 190... / Số dư: VND 125,000 / LUU TRUNG KIEN chuyen")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .font(.subheadline)
                }

                Section("VPBank NEO") {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Trigger: App VPBank NEO")
                        Text("Action: Nhập giao dịch VPBank NEO")
                        Text("Mapping: Title → Title • Subtitle → Subtitle • Body → Body • Date → Thời gian thông báo")
                            .foregroundStyle(.secondary)
                        Text("Mẫu: - 2,000 đ / Tài khoản: 03*****21 / Số dư: 1,011,846 đ")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    }
                    .font(.subheadline)
                }

                Section("Nhật ký nhận thông báo (\(logs.count))") {
                    if logs.isEmpty {
                        Text("Chưa có thông báo nào được chuyển vào app.")
                            .foregroundStyle(.secondary)
                    } else {
                        ForEach(logs, id: \.id) { log in
                            ImportLogRow(log: log)
                        }

                        Button("Xoá nhật ký", role: .destructive) {
                            showingClearConfirmation = true
                        }
                    }
                }

                Section("Lưu ý") {
                    Text("App không đọc trực tiếp Notification Center. Shortcuts nhận notification rồi chuyển Title, Subtitle, Body và Date vào App Intent.")
                    Text("Nếu nhật ký báo Bỏ qua, mở log để xem Title/Subtitle/Body đã được gắn đúng chưa.")
                    Text("Nội dung được xử lý và lưu hoàn toàn trên thiết bị. Nhật ký chỉ giữ 100 bản ghi gần nhất và có thể xoá bất cứ lúc nào.")
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Cài đặt")
            .confirmationDialog(
                "Xoá toàn bộ nhật ký?",
                isPresented: $showingClearConfirmation,
                titleVisibility: .visible
            ) {
                Button("Xoá nhật ký", role: .destructive) {
                    clearLogs()
                }
                Button("Huỷ", role: .cancel) {}
            }
        }
    }

    private func clearLogs() {
        for log in logs {
            modelContext.delete(log)
        }
        try? modelContext.save()
    }
}

private struct ImportLogRow: View {
    let log: ImportLog

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(log.bank.shortName)
                    .font(.caption.weight(.semibold))
                Spacer()
                Text(log.outcome.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(outcomeColor)
            }

            Text(Formatters.logTimestamp.string(from: log.timestamp))
                .font(.caption2)
                .foregroundStyle(.secondary)

            Text(log.detail)
                .font(.subheadline)

            if log.outcome == .ignored || log.outcome == .failed {
                Text("Title: \(displayValue(log.title))")
                Text("Subtitle: \(displayValue(log.subtitle))")
                Text("Body: \(displayValue(log.bodyText))")
                    .lineLimit(3)
            }
        }
        .font(.caption2)
        .foregroundStyle(.secondary)
        .padding(.vertical, 2)
    }

    private var outcomeColor: Color {
        switch log.outcome {
        case .saved:
            return .green
        case .duplicate:
            return .orange
        case .ignored:
            return .gray
        case .failed:
            return .red
        }
    }

    private func displayValue(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "(trống)" : trimmed
    }
}
