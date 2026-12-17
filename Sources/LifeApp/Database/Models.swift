import Foundation
import GRDB

struct BudgetCategory: Codable, Identifiable, Equatable, FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "budgetCategory"

    var id: Int64?
    var name: String
    var symbol: String
    var monthlyBudgetCents: Int

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}

/// Negative amountCents is an expense, positive is income.
struct LedgerEntry: Codable, Identifiable, Equatable, FetchableRecord, MutablePersistableRecord {
    static let databaseTableName = "ledgerEntry"

    var id: Int64?
    var date: Date
    var amountCents: Int
    var note: String
    var categoryId: Int64?

    mutating func didInsert(_ inserted: InsertionSuccess) {
        id = inserted.rowID
    }
}
