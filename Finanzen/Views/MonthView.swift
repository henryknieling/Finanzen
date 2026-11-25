import SwiftUI

struct MonthView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @StateObject private var viewModel: MonthViewModel
    @State private var showingHistory = false
    @FocusState private var budgetFieldFocused: Bool

    init(store: FinanceStore) {
        _viewModel = StateObject(wrappedValue: MonthViewModel(store: store))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    monthPicker

                    if viewModel.hasBudget {
                        monthlyOverview
                    } else {
                        ContentUnavailableView(
                            "Monatsbudget festlegen",
                            systemImage: "calendar.badge.plus",
                            description: Text("Lege zuerst dein Budget fest. Danach siehst du hier die Aufteilung für den Monat.")
                        )
                    }

                    budgetInputCard

                    DatePicker(
                        "Aufteilung beginnt am",
                        selection: Binding(
                            get: { viewModel.budgetStartDate },
                            set: viewModel.setBudgetStartDate
                        ),
                        in: viewModel.budgetStartRange,
                        displayedComponents: .date
                    )
                    .environment(\.locale, .current)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 12)
                    .surfaceCard()

                    if viewModel.hasBudget {
                        Text("Der Restbetrag wird ab dem gewählten Starttag gleichmäßig auf die verbleibenden Tage verteilt.")
                            .font(.footnote)
                            .foregroundStyle(.secondary)
                            .padding(.horizontal, 6)
                    }
                }
                .frame(maxWidth: 620)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 24)
                .frame(maxWidth: .infinity)
            }
            .animation(.smooth, value: viewModel.hasBudget)
            .scrollDismissesKeyboard(.interactively)
            .background(Color(uiColor: .systemGroupedBackground))
            .navigationTitle("Monatsbudget")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { showingHistory = true } label: { Image(systemName: "clock.arrow.circlepath") }
                        .accessibilityLabel("Verlauf anzeigen")
                }
                if viewModel.hasUnsavedBudget {
                    ToolbarItem(placement: .confirmationAction) {
                        Button("Budget speichern", systemImage: "checkmark", action: saveBudget)
                            .labelStyle(.iconOnly)
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Fertig") { budgetFieldFocused = false }
                        .fontWeight(.semibold)
                }
            }
            .onAppear(perform: focusIfBudgetIsMissing)
            .sheet(isPresented: $showingHistory) {
                HistoryView(store: viewModel.store)
            }
        }
    }

    private var monthPicker: some View {
        HStack(spacing: 0) {
            monthButton(symbol: "chevron.left", label: "Vorheriger Monat", offset: -1)
            Spacer(minLength: 4)
            Text(viewModel.title)
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .contentTransition(.interpolate)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: 4)
            monthButton(symbol: "chevron.right", label: "Nächster Monat", offset: 1)
        }
        .padding(4)
        .surfaceCard(cornerRadius: 26)
    }

    private func monthButton(symbol: String, label: String, offset: Int) -> some View {
        Button { moveMonth(by: offset) } label: {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }

    private var monthlyOverview: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Im Monat übrig")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Text(viewModel.remaining, format: .currency(code: "EUR").locale(.current))
                    .font(.system(size: 38, weight: .bold, design: .rounded))
                    .monospacedDigit()
                    .foregroundStyle(viewModel.remaining < 0 ? .red : .primary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .contentTransition(.numericText(value: viewModel.remaining))
                    .animation(.smooth, value: viewModel.remaining)
            }

            VStack(alignment: .leading, spacing: 8) {
                ProgressView(value: viewModel.spendingProgress)
                    .progressViewStyle(SlimBarStyle())
                    .accessibilityLabel("Monatsbudget")
                    .accessibilityValue("\(viewModel.spendingPercentage) \(String(localized: "Prozent ausgegeben"))")
                HStack(alignment: .firstTextBaseline) {
                    Text("\(viewModel.spent, format: .currency(code: "EUR").locale(.current)) \(String(localized: "von"))")
                    Spacer(minLength: 8)
                    Text(viewModel.budget, format: .currency(code: "EUR").locale(.current))
                        .foregroundStyle(.primary)
                }
                .font(.footnote.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(.secondary)
            }
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard(cornerRadius: 24)
    }

    private var budgetInputCard: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Monatsbudget")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextField("0,00", text: $viewModel.budgetInput)
                    .font(.system(.title, design: .rounded, weight: .bold))
                    .monospacedDigit()
                    .keyboardType(.decimalPad)
                    .focused($budgetFieldFocused)
                    .textFieldStyle(.plain)
                    .accessibilityLabel("Monatsbudget in Euro")
            }
            Text("€")
                .font(.title.bold())
                .foregroundStyle(Color.navy)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard(cornerRadius: 24)
        .overlay {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .strokeBorder(Color.navy.opacity(budgetFieldFocused ? 0.6 : 0), lineWidth: 1.5)
        }
        .animation(.smooth(duration: 0.2), value: budgetFieldFocused)
        .contentShape(Rectangle())
        .onTapGesture { budgetFieldFocused = true }
    }

    private func moveMonth(by offset: Int) {
        withAnimation(.smooth) {
            viewModel.moveMonth(by: offset)
        }
        focusIfBudgetIsMissing()
    }

    private func focusIfBudgetIsMissing() {
        guard !viewModel.hasBudget else { return }
        Task {
            try? await Task.sleep(for: .milliseconds(350))
            budgetFieldFocused = true
        }
    }

    private func saveBudget() {
        guard viewModel.saveBudget() else { return }
        budgetFieldFocused = false
    }
}
