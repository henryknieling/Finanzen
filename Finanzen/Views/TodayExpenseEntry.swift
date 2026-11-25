import SwiftUI

struct ExpenseEntry: View {
    @Environment(\.undoManager) private var undoManager
    @State private var showingDeleteConfirmation = false

    let store: FinanceStore
    let expense: Expense
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            ExpenseRow(expense: expense)
        }
        .buttonStyle(.plain)
        .swipeActions(edge: .trailing, allowsFullSwipe: true) {
            Button {
                showingDeleteConfirmation = true
            } label: {
                Label("Löschen", systemImage: "trash")
            }
            .tint(.red)
        }
        .confirmationDialog("Wirklich löschen?", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
            Button("Löschen", role: .destructive) {
                store.delete(expense, using: undoManager)
            }
            Button("Abbrechen", role: .cancel) { }
        } message: {
            Text("Möchtest du diese Ausgabe löschen?")
        }
    }
}
