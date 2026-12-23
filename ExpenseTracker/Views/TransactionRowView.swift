import SwiftUI

struct TransactionRowView: View {
    let transaction: Transaction

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: transaction.category.systemImage)
                .font(.headline)
                .foregroundStyle(transaction.category.color)
                .frame(width: 40, height: 40)
                .background(transaction.category.color.opacity(0.15), in: Circle())

            VStack(alignment: .leading, spacing: 3) {
                Text(transaction.displayTitle)
                    .font(.body.weight(.medium))
                    .lineLimit(1)
                Text(subtitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 3) {
                Text(amountText)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(transaction.direction == .credit ? Color.green : Color.primary)
                Text(transaction.category.displayName)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(.vertical, 2)
    }

    private var subtitle: String {
        var parts = [transaction.bank.shortName]
        if let account = transaction.accountMasked, !account.isEmpty {
            parts.append(account)
        }
        parts.append(Formatters.time.string(from: transaction.occurredAt))
        return parts.joined(separator: " • ")
    }

    private var amountText: String {
        "\(transaction.direction.sign)\(Formatters.vnd(transaction.amount))"
    }
}
