import Foundation
import Combine
import GRDB

/// Observes the database and publishes categories and entries to SwiftUI.
final class MoneyStore: ObservableObject {
    @Published private(set) var categories: [BudgetCategory] = []
    @Published private(set) var entries: [LedgerEntry] = []
    @Published var lastError: String?

    private let database: AppDatabase
    private var cancellables = Set<AnyCancellable>()

    init(database: AppDatabase) {
        self.database = database

        ValueObservation
            .tracking { db in try BudgetCategory.order(Column("name")).fetchAll(db) }
            .publisher(in: database.dbQueue)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.lastError = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] value in self?.categories = value }
            )
            .store(in: &cancellables)

        ValueObservation
            .tracking { db in try LedgerEntry.order(Column("date").desc).fetchAll(db) }
            .publisher(in: database.dbQueue)
            .sink(
                receiveCompletion: { [weak self] completion in
                    if case .failure(let error) = completion {
                        self?.lastError = error.localizedDescription
                    }
                },
                receiveValue: { [weak self] value in self?.entries = value }
            )
            .store(in: &cancellables)
    }

    func addEntry(date: Date, amountCents: Int, note: String, categoryId: Int64?) {
        do {
            try database.dbQueue.write { db in
                var entry = LedgerEntry(id: nil, date: date, amountCents: amountCents, note: note, categoryId: categoryId)
                try entry.insert(db)
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func deleteEntries(_ toDelete: [LedgerEntry]) {
        let ids = toDelete.compactMap { $0.id }
        do {
            _ = try database.dbQueue.write { db in
                try LedgerEntry.deleteAll(db, keys: ids)
            }
        } catch {
            lastError = error.localizedDescription
        }
    }

    func setBudget(categoryId: Int64?, cents: Int) {
        guard let categoryId else { return }
        do {
            try database.dbQueue.write { db in
                if var category = try BudgetCategory.fetchOne(db, key: categoryId) {
                    category.monthlyBudgetCents = cents
                    try category.update(db)
                }
            }
        } catch {
            lastError = error.localizedDescription
        }
    }
}
