import SwiftUI

struct ExpenseRow: View {
    let expense: Expense

    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: ExpenseCategory.icon(for: expense.category))
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.navy)
                .frame(width: 40, height: 40)
                .background(Color.navy.opacity(0.1), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(ExpenseCategory.localizedName(for: expense.category))
                    .font(.body.weight(.medium))
                Text(expense.note.isEmpty ? expense.date.formatted(date: .omitted, time: .shortened) : expense.note)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text(expense.amount, format: .currency(code: "EUR").locale(.current))
                .font(.body.weight(.semibold))
                .monospacedDigit()
        }
        .padding(.vertical, 6)
        .contentShape(Rectangle())
    }
}
