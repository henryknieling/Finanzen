import SwiftUI

struct ExpenseEditorView: View {
    @StateObject private var viewModel: ExpenseEditorViewModel
    @Environment(\.dismiss) private var dismiss
    @FocusState private var amountFieldFocused: Bool
    @State private var showingDeleteConfirmation = false

    init(store: FinanceStore, expense: Expense?, defaultDate: Date = .now) {
        _viewModel = StateObject(wrappedValue: ExpenseEditorViewModel(store: store, expense: expense, defaultDate: defaultDate))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(spacing: 6) {
                        Text("Betrag")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.secondary)
                        HStack(alignment: .firstTextBaseline, spacing: 6) {
                            TextField("0,00", text: $viewModel.amountText)
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .monospacedDigit()
                                .keyboardType(.decimalPad)
                                .focused($amountFieldFocused)
                                .textFieldStyle(.plain)
                                .multilineTextAlignment(.trailing)
                                .minimumScaleFactor(0.5)
                            Text("€")
                                .font(.system(size: 52, weight: .bold, design: .rounded))
                                .foregroundStyle(Color.navy)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity)
                        .padding(.horizontal, 24)
                    }
                    .padding(.vertical, 20)
                    .frame(maxWidth: .infinity)

                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Label("Kategorie", systemImage: "square.grid.2x2")
                                .foregroundStyle(.primary)
                            Spacer()
                            Picker("Kategorie", selection: $viewModel.category) {
                                ForEach(viewModel.categories, id: \.self) { category in
                                    Label(ExpenseCategory.localizedName(for: category), systemImage: ExpenseCategory.icon(for: category))
                                }
                            }
                            .labelsHidden()
                            .pickerStyle(.menu)
                            .tint(.navy)
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 14)

                        Divider().padding(.leading, 18)

                        HStack(spacing: 12) {
                            Image(systemName: "text.alignleft")
                                .foregroundStyle(.secondary)
                                .frame(width: 20)
                            TextField("Notiz (optional)", text: $viewModel.note)
                        }
                        .padding(.horizontal, 18)
                        .padding(.vertical, 16)

                        Divider().padding(.leading, 18)

                        DatePicker("Datum", selection: $viewModel.date, displayedComponents: [.date, .hourAndMinute])
                            .padding(.horizontal, 18)
                            .padding(.vertical, 14)
                    }
                    .surfaceCard(cornerRadius: 24)

                    if viewModel.original != nil {
                        Button("Ausgabe löschen", systemImage: "trash", role: .destructive) {
                            showingDeleteConfirmation = true
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(18)
                        .surfaceCard()
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle(viewModel.original == nil ? "Neue Ausgabe" : "Ausgabe bearbeiten")
            .navigationBarTitleDisplayMode(.inline)
            .task {
                guard viewModel.shouldFocusAmount else { return }
                try? await Task.sleep(for: .milliseconds(300))
                amountFieldFocused = true
            }
            .toolbar {
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Fertig") { amountFieldFocused = false }
                        .fontWeight(.semibold)
                }
                ToolbarItem(placement: .cancellationAction) {
                    Button { dismiss() } label: { Image(systemName: "xmark") }
                        .accessibilityLabel("Abbrechen")
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(action: save) { Image(systemName: "checkmark") }
                        .accessibilityLabel("Sichern")
                        .disabled(!viewModel.canSave)
                }
            }
            .confirmationDialog("Wirklich löschen?", isPresented: $showingDeleteConfirmation, titleVisibility: .visible) {
                Button("Löschen", role: .destructive, action: delete)
                Button("Abbrechen", role: .cancel) { }
            }
        }
    }

    private func save() {
        guard viewModel.save() else { return }
        dismiss()
    }

    private func delete() {
        viewModel.delete()
        dismiss()
    }
}
