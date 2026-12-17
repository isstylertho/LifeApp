import Foundation
import GRDB

final class AppDatabase {
    let dbQueue: DatabaseQueue

    init(dbQueue: DatabaseQueue) throws {
        self.dbQueue = dbQueue
        try AppDatabase.migrator.migrate(dbQueue)
    }

    /// On-device database inside the app sandbox.
    static func makeShared() throws -> AppDatabase {
        let directory = try FileManager.default.url(
            for: .applicationSupportDirectory,
            in: .userDomainMask,
            appropriateFor: nil,
            create: true
        )
        let url = directory.appendingPathComponent("life.sqlite")
        let queue = try DatabaseQueue(path: url.path)
        return try AppDatabase(dbQueue: queue)
    }

    /// For unit tests.
    static func makeInMemory() throws -> AppDatabase {
        try AppDatabase(dbQueue: try DatabaseQueue())
    }

    private static var migrator: DatabaseMigrator {
        var migrator = DatabaseMigrator()

        migrator.registerMigration("v1-money") { db in
            try db.create(table: "budgetCategory") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("name", .text).notNull()
                t.column("symbol", .text).notNull()
                t.column("monthlyBudgetCents", .integer).notNull().defaults(to: 0)
            }
            try db.create(table: "ledgerEntry") { t in
                t.autoIncrementedPrimaryKey("id")
                t.column("date", .datetime).notNull()
                t.column("amountCents", .integer).notNull()
                t.column("note", .text).notNull().defaults(to: "")
                t.column("categoryId", .integer)
                    .references("budgetCategory", onDelete: .setNull)
            }
        }

        migrator.registerMigration("v1-seed-categories") { db in
            let defaults: [(String, String, Int)] = [
                ("Groceries", "cart", 40000),
                ("Rent", "house", 0),
                ("Transport", "car", 15000),
                ("Dining", "fork.knife", 15000),
                ("Utilities", "bolt", 0),
                ("Fun", "gamecontroller", 10000),
                ("Income", "banknote", 0),
                ("Other", "tag", 0),
            ]
            for (name, symbol, budget) in defaults {
                var category = BudgetCategory(id: nil, name: name, symbol: symbol, monthlyBudgetCents: budget)
                try category.insert(db)
            }
        }

        return migrator
    }
}
