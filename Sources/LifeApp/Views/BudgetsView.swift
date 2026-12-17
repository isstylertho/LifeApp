import SwiftUI

struct BudgetsView: View {
    @ObservedObject var store: MoneyStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(store.categories) { category in
                        BudgetRow(category: category) { cents in
                            store.setBudget(categoryId: category.id, cents: cents)
                        }
                    }
                } footer: {
                    Text("Monthly budget per category. Leave at 0 for no budget.")
                }
            }
            .navigationTitle("Budgets")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

private struct BudgetRow: View {
    let category: BudgetCategory
    let onChange: (Int) -> Void
    @State private var text: String

    init(category: BudgetCategory, onChange: @escaping (Int) -> Void) {
        self.category = category
        self.onChange = onChange
        let dollars = Double(category.monthlyBudgetCents) / 100
        _text = State(initialValue: category.monthlyBudgetCents == 0 ? "" : String(format: "%.2f", dollars))
    }

    var body: some View {
        HStack {
            Label(category.name, systemImage: category.symbol)
            Spacer()
            TextField("0", text: $text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 110)
                .onChange(of: text) { _, newValue in
                    if newValue.isEmpty {
                        onChange(0)
                    } else if let cents = Money.parseCents(newValue) {
                        onChange(cents)
                    }
                }
        }
    }
}
