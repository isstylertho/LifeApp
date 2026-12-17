import SwiftUI

struct MoneyView: View {
    @ObservedObject var store: MoneyStore
    @State private var showingAdd = false
    @State private var showingBudgets = false

    private var interval: DateInterval {
        BudgetMath.monthInterval(containing: Date())
    }

    private var categoriesById: [Int64: BudgetCategory] {
        Dictionary(uniqueKeysWithValues: store.categories.compactMap { category in
            category.id.map { ($0, category) }
        })
    }

    private var statuses: [BudgetStatus] {
        BudgetMath.statuses(categories: store.categories, entries: store.entries, in: interval)
            .filter { $0.budgetCents > 0 }
    }

    private var recent: [LedgerEntry] {
        Array(store.entries.prefix(50))
    }

    var body: some View {
        NavigationStack {
            List {
                Section("This month") {
                    let income = BudgetMath.incomeCents(store.entries, in: interval)
                    let spent = BudgetMath.spentCents(store.entries, in: interval)
                    summaryRow("Income", cents: income, color: .green)
                    summaryRow("Spent", cents: spent, color: .red)
                    summaryRow("Net", cents: income - spent, color: income - spent >= 0 ? .green : .red)
                }

                if !statuses.isEmpty {
                    Section("Budgets") {
                        ForEach(statuses) { status in
                            budgetRow(status)
                        }
                    }
                }

                Section("Recent") {
                    if recent.isEmpty {
                        Text("No transactions yet. Tap + to add one.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(recent) { entry in
                        entryRow(entry)
                    }
                    .onDelete { offsets in
                        store.deleteEntries(offsets.map { recent[$0] })
                    }
                }

                if let error = store.lastError {
                    Section("Error") {
                        Text(error).foregroundStyle(.red)
                    }
                }
            }
            .navigationTitle("Money")
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Budgets") { showingBudgets = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showingAdd = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingAdd) {
                AddEntryView(store: store)
            }
            .sheet(isPresented: $showingBudgets) {
                BudgetsView(store: store)
            }
        }
    }

    private func summaryRow(_ title: String, cents: Int, color: Color) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(Money.format(cents: cents))
                .foregroundStyle(color)
                .monospacedDigit()
        }
    }

    private func budgetRow(_ status: BudgetStatus) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Label(status.category.name, systemImage: status.category.symbol)
                Spacer()
                Text("\(Money.format(cents: status.spentCents)) of \(Money.format(cents: status.budgetCents))")
                    .font(.footnote)
                    .foregroundStyle(status.isOver ? .red : .secondary)
                    .monospacedDigit()
            }
            ProgressView(value: min(status.fraction, 1))
                .tint(status.isOver ? .red : .accentColor)
        }
        .padding(.vertical, 2)
    }

    private func entryRow(_ entry: LedgerEntry) -> some View {
        let category = entry.categoryId.flatMap { categoriesById[$0] }
        return HStack {
            Image(systemName: category?.symbol ?? "tag")
                .frame(width: 28)
                .foregroundStyle(.secondary)
            VStack(alignment: .leading) {
                Text(entry.note.isEmpty ? (category?.name ?? "Transaction") : entry.note)
                Text(entry.date, style: .date)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            Text(Money.format(cents: entry.amountCents))
                .foregroundStyle(entry.amountCents < 0 ? Color.primary : Color.green)
                .monospacedDigit()
        }
    }
}
