import SwiftUI

struct TodayView: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var viewModel: TodayViewModel
    @State private var showingAddExpense = false
    @State private var selectedExpense: Expense?

    init(store: FinanceStore) {
        _viewModel = StateObject(wrappedValue: TodayViewModel(store: store))
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    VStack(spacing: 12) {
                        dailyBalanceCard
                        budgetDetails
                    }
                    .listRowInsets(EdgeInsets(top: 4, leading: 16, bottom: 12, trailing: 16))
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                }

                Section {
                    if viewModel.expenses.isEmpty {
                        ContentUnavailableView("Keine Ausgaben", systemImage: "eurosign.circle", description: Text("Füge deine erste Ausgabe hinzu."))
                            .listRowBackground(Color.clear)
                    } else {
                        ForEach(viewModel.expenses) { expense in
                            ExpenseEntry(store: viewModel.store, expense: expense) {
                                selectedExpense = expense
                            }
                        }
                    }
                } header: {
                    HStack {
                        Text("Heutige Ausgaben")
                        Spacer()
                        if !viewModel.expenses.isEmpty {
                            Text("\(viewModel.expenses.count)")
                                .monospacedDigit()
                                .accessibilityLabel("Ausgaben")
                        }
                    }
                    .font(.footnote.weight(.semibold))
                    .textCase(nil)
                }
            }
            .listStyle(.insetGrouped)
            .scrollContentBackground(.hidden)
            .background(Color(uiColor: .systemGroupedBackground))
            .animation(.smooth, value: viewModel.expenses)
            .refreshable { viewModel.refresh() }
            .onChange(of: scenePhase) { _, phase in
                if phase == .active { viewModel.refresh() }
            }
            .navigationTitle("Heute")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button { showingAddExpense = true } label: {
                        Label("Ausgabe erfassen", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAddExpense) {
                ExpenseEditorView(store: viewModel.store, expense: nil)
            }
            .sheet(item: $selectedExpense) { expense in
                ExpenseEditorView(store: viewModel.store, expense: expense)
            }
        }
    }

    private var dailyBalanceCard: some View {
        VStack(alignment: .leading, spacing: 22) {
            VStack(alignment: .leading, spacing: 6) {
                Text(Date.now.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(.current)).uppercased())
                    .font(.caption.weight(.semibold))
                    .tracking(0.8)
                    .foregroundStyle(Color.ledgerMint)
                Text("Heute verfügbar")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
            }

            Text(viewModel.dailyAvailable, format: .currency(code: "EUR").locale(.current))
                .font(.system(size: 46, weight: .bold, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(viewModel.dailyAvailable < 0 ? Color.red : Color.white)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 1 : 0.5)
                .contentTransition(.numericText(value: viewModel.dailyAvailable))
                .animation(.smooth, value: viewModel.dailyAvailable)

            VStack(alignment: .leading, spacing: 10) {
                ProgressView(value: viewModel.spendingProgress)
                    .progressViewStyle(SlimBarStyle(fill: .ledgerMint, track: .white.opacity(0.18)))
                    .accessibilityLabel("Tageslimit")
                    .accessibilityValue("\(viewModel.spendingPercentage) \(String(localized: "Prozent ausgegeben"))")
                HStack(alignment: .firstTextBaseline) {
                    Text("\(viewModel.spentToday, format: .currency(code: "EUR").locale(.current)) \(String(localized: "von"))")
                    Spacer(minLength: 8)
                    Text(viewModel.dailyLimit, format: .currency(code: "EUR").locale(.current))
                        .foregroundStyle(.white)
                }
                .font(.footnote.weight(.medium))
                .monospacedDigit()
                .foregroundStyle(.white.opacity(0.7))
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity, alignment: .leading)
        .heroCard()
    }

    @ViewBuilder
    private var budgetDetails: some View {
        if dynamicTypeSize.isAccessibilitySize {
            VStack(spacing: 12) {
                detailTile(title: "Tageslimit", amount: viewModel.dailyLimit, symbol: "gauge.with.needle")
                detailTile(title: "Morgen verfügbar", amount: viewModel.tomorrowLimit, symbol: "sunrise")
            }
        } else {
            HStack(spacing: 12) {
                detailTile(title: "Tageslimit", amount: viewModel.dailyLimit, symbol: "gauge.with.needle")
                detailTile(title: "Morgen verfügbar", amount: viewModel.tomorrowLimit, symbol: "sunrise")
            }
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private func detailTile(title: String, amount: Double, symbol: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.navy)
                .accessibilityHidden(true)
            Text(title)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .lineLimit(2, reservesSpace: !dynamicTypeSize.isAccessibilitySize)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            Text(amount, format: .currency(code: "EUR").locale(.current))
                .font(.title3.weight(.semibold))
                .monospacedDigit()
                .foregroundStyle(amount < 0 ? .red : .primary)
                .lineLimit(dynamicTypeSize.isAccessibilitySize ? 2 : 1)
                .minimumScaleFactor(dynamicTypeSize.isAccessibilitySize ? 1 : 0.7)
                .contentTransition(.numericText(value: amount))
                .animation(.smooth, value: amount)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .surfaceCard(cornerRadius: 22)
    }
}
