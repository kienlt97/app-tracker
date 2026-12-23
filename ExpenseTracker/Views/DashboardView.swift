import Charts
import SwiftData
import SwiftUI

struct DashboardView: View {
    @Query(sort: \Transaction.occurredAt, order: .reverse) private var transactions: [Transaction]
    @State private var selectedMonth: Date = DashboardView.startOfCurrentMonth()
    @State private var showingAdd = false
    private let calendar = Calendar.current

    private var summary: MonthlySummary {
        MonthlySummary(transactions: transactions, month: selectedMonth, calendar: calendar)
    }

    private var monthDebitTransactions: [Transaction] {
        transactions.filter { transaction in
            transaction.direction == .debit &&
                calendar.isDate(transaction.occurredAt, equalTo: selectedMonth, toGranularity: .month)
        }
    }

    private var recentTransactions: [Transaction] {
        Array(monthDebitTransactions.sorted { $0.occurredAt > $1.occurredAt }.prefix(5))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    monthNavigator
                    summaryCard
                    if summary.hasSpending {
                        dailyChartCard
                        categoryCard
                    } else {
                        emptyMonthCard
                    }
                    recentCard
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Tổng quan")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Thêm giao dịch")
                }
            }
            .sheet(isPresented: $showingAdd) {
                NavigationStack {
                    TransactionEditorView()
                }
            }
        }
    }

    private static func startOfCurrentMonth() -> Date {
        let calendar = Calendar.current
        return calendar.date(from: calendar.dateComponents([.year, .month], from: Date())) ?? Date()
    }

    private var monthNavigator: some View {
        HStack {
            Button {
                shiftMonth(-1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.headline)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Tháng trước")

            Spacer()

            Text(Formatters.monthTitle(selectedMonth))
                .font(.title3.weight(.semibold))

            Spacer()

            Button {
                shiftMonth(1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.headline)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Tháng sau")
        }
        .buttonStyle(.plain)
    }

    private var summaryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Chi tiêu \(Formatters.monthTitle(selectedMonth).lowercased())")
                .font(.subheadline.weight(.medium))
                .opacity(0.9)

            Text(Formatters.vnd(summary.totalSpent))
                .font(.system(size: 34, weight: .bold, design: .rounded))
                .minimumScaleFactor(0.7)
                .lineLimit(1)

            HStack(alignment: .top, spacing: 18) {
                summaryMetric(title: "Giao dịch", value: "\(summary.transactionCount)")
                summaryMetric(title: "Trung bình/ngày", value: Formatters.vnd(summary.averagePerDay))
                if let ratio = summary.spendingChangeRatio {
                    summaryMetric(title: "So tháng trước", value: Formatters.percent(ratio))
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            LinearGradient(
                colors: [Color.accentColor, Color.accentColor.opacity(0.72)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24, style: .continuous)
        )
        .foregroundStyle(.white)
    }

    private func summaryMetric(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(title)
                .font(.caption2)
                .opacity(0.8)
            Text(value)
                .font(.footnote.weight(.semibold))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
    }

    private var dailyChartCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Chi tiêu theo ngày")
                .font(.headline)

            Chart {
                ForEach(summary.dailyTotals) { item in
                    BarMark(
                        x: .value("Ngày", item.date, unit: .day),
                        y: .value("Chi tiêu", item.amount)
                    )
                    .foregroundStyle(Color.accentColor)
                    .cornerRadius(4)
                }
            }
            .chartYAxis {
                AxisMarks(position: .leading, values: .automatic(desiredCount: 4)) { value in
                    AxisGridLine()
                    AxisValueLabel {
                        if let amount = value.as(Double.self) {
                            Text(Formatters.compactVND(amount))
                                .font(.caption2)
                        }
                    }
                }
            }
            .frame(height: 190)
        }
        .padding(16)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    private var categoryCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Theo danh mục")
                .font(.headline)

            ForEach(summary.categoryTotals) { item in
                CategoryTotalRow(item: item, maxAmount: summary.maxCategoryAmount)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    private var emptyMonthCard: some View {
        VStack(spacing: 10) {
            Image(systemName: "tray")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text("Chưa có chi tiêu trong tháng này")
                .font(.headline)
            Text("Cấu hình Shortcuts trong tab Cài đặt hoặc thêm giao dịch thủ công.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
            Button("Thêm giao dịch") {
                showingAdd = true
            }
            .buttonStyle(.borderedProminent)
            .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    private var recentCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Giao dịch gần đây")
                .font(.headline)

            if recentTransactions.isEmpty {
                Text("Chưa có giao dịch chi tiêu trong tháng.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            } else {
                VStack(spacing: 0) {
                    ForEach(recentTransactions, id: \.id) { transaction in
                        NavigationLink {
                            TransactionEditorView(transaction: transaction)
                        } label: {
                            TransactionRowView(transaction: transaction)
                                .padding(.vertical, 8)
                        }
                        .buttonStyle(.plain)

                        if transaction.id != recentTransactions.last?.id {
                            Divider()
                        }
                    }
                }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            Color(.secondarySystemGroupedBackground),
            in: RoundedRectangle(cornerRadius: 20, style: .continuous)
        )
    }

    private func shiftMonth(_ delta: Int) {
        let base = calendar.date(from: calendar.dateComponents([.year, .month], from: selectedMonth)) ?? selectedMonth
        selectedMonth = calendar.date(byAdding: .month, value: delta, to: base) ?? selectedMonth
    }
}

private struct CategoryTotalRow: View {
    let item: CategoryTotal
    let maxAmount: Decimal

    private var progress: Double {
        let maxValue = NSDecimalNumber(decimal: maxAmount).doubleValue
        guard maxValue > 0 else { return 0 }
        return NSDecimalNumber(decimal: item.amount).doubleValue / maxValue
    }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: item.category.systemImage)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(item.category.color)
                .frame(width: 34, height: 34)
                .background(
                    item.category.color.opacity(0.15),
                    in: RoundedRectangle(cornerRadius: 10, style: .continuous)
                )

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Text(item.category.displayName)
                        .font(.subheadline.weight(.medium))
                    Spacer()
                    Text(Formatters.vnd(item.amount))
                        .font(.subheadline.weight(.semibold))
                }
                ProgressView(value: progress)
                    .tint(item.category.color)
            }
        }
    }
}
