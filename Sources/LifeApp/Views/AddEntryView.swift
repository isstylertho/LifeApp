import SwiftUI

struct AddEntryView: View {
    @ObservedObject var store: MoneyStore
    @Environment(\.dismiss) private var dismiss

    @State private var isExpense = true
    @State private var amountText = ""
    @State private var categoryId: Int64?
    @State private var date = Date()
    @State private var note = ""

    private var amountCents: Int? {
        guard let cents = Money.parseCents(amountText), cents > 0 else { return nil }
        return cents
    }

    var body: some View {
        NavigationStack {
            Form {
                Picker("Type", selection: $isExpense) {
                    Text("Expense").tag(true)
                    Text("Income").tag(false)
                }
                .pickerStyle(.segmented)

                TextField("Amount", text: $amountText)
                    .keyboardType(.decimalPad)

                Picker("Category", selection: $categoryId) {
                    Text("None").tag(nil as Int64?)
                    ForEach(store.categories) { category in
                        Label(category.name, systemImage: category.symbol)
                            .tag(category.id)
                    }
                }

                DatePicker("Date", selection: $date, displayedComponents: .date)

                TextField("Note (optional)", text: $note)
            }
            .navigationTitle("New transaction")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        guard let cents = amountCents else { return }
                        store.addEntry(
                            date: date,
                            amountCents: isExpense ? -cents : cents,
                            note: note,
                            categoryId: categoryId
                        )
                        dismiss()
                    }
                    .disabled(amountCents == nil)
                }
            }
        }
    }
}
