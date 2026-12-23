import Foundation

struct CategoryTotal: Identifiable, Hashable {
    let category: TransactionCategory
    let amount: Decimal

    var id: String { category.id }
}

struct DailyTotal: Identifiable, Hashable {
    let date: Date
    let amount: Double

    var id: Date { date }
}

struct MonthlySummary {
    let month: Date
    let totalSpent: Decimal
    let previousMonthSpent: Decimal
    let transactionCount: Int
    let averagePerDay: Decimal
    let dailyTotals: [DailyTotal]
    let categoryTotals: [CategoryTotal]

    init(
        transactions: [Transaction],
        month: Date,
        now: Date = Date(),
        calendar: Calendar = .current
    ) {
        let monthStart = calendar.date(from: calendar.dateComponents([.year, .month], from: month)) ?? month
        self.month = monthStart

        let currentMonth = transactions.filter { transaction in
            transaction.direction == .debit &&
                calendar.isDate(transaction.occurredAt, equalTo: monthStart, toGranularity: .month)
        }

        let total = currentMonth.reduce(Decimal(0)) { $0 + $1.amount }
        self.totalSpent = total
        self.transactionCount = currentMonth.count

        let previousMonth = calendar.date(byAdding: .month, value: -1, to: monthStart) ?? monthStart
        self.previousMonthSpent = transactions
            .filter { transaction in
                transaction.direction == .debit &&
                    calendar.isDate(transaction.occurredAt, equalTo: previousMonth, toGranularity: .month)
            }
            .reduce(Decimal(0)) { $0 + $1.amount }

        let daysInMonth = max(calendar.range(of: .day, in: .month, for: monthStart)?.count ?? 1, 1)
        let divisor: Int
        if calendar.isDate(monthStart, equalTo: now, toGranularity: .month) {
            divisor = max(calendar.component(.day, from: now), 1)
        } else {
            divisor = daysInMonth
        }
        self.averagePerDay = total / Decimal(divisor)

        let groupedByDay = Dictionary(grouping: currentMonth) { transaction in
            calendar.startOfDay(for: transaction.occurredAt)
        }
        self.dailyTotals = groupedByDay
            .map { date, items in
                let sum = items.reduce(Decimal(0)) { $0 + $1.amount }
                return DailyTotal(date: date, amount: NSDecimalNumber(decimal: sum).doubleValue)
            }
            .sorted { $0.date < $1.date }

        let groupedByCategory = Dictionary(grouping: currentMonth, by: \.category)
        self.categoryTotals = groupedByCategory
            .map { category, items in
                CategoryTotal(
                    category: category,
                    amount: items.reduce(Decimal(0)) { $0 + $1.amount }
                )
            }
            .filter { $0.amount > 0 }
            .sorted { $0.amount > $1.amount }
    }

    var hasSpending: Bool {
        totalSpent > 0
    }

    var spendingChangeRatio: Double? {
        guard previousMonthSpent > 0 else { return nil }
        let current = NSDecimalNumber(decimal: totalSpent).doubleValue
        let previous = NSDecimalNumber(decimal: previousMonthSpent).doubleValue
        return (current - previous) / previous
    }

    var maxCategoryAmount: Decimal {
        categoryTotals.map(\.amount).max() ?? 0
    }
}
