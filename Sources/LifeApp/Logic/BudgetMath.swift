import Foundation

struct BudgetStatus: Identifiable, Equatable {
    let category: BudgetCategory
    let spentCents: Int
    var budgetCents: Int { category.monthlyBudgetCents }
    var id: Int64 { category.id ?? 0 }

    /// 0 when there is no budget, otherwise spent divided by budget (can exceed 1).
    var fraction: Double {
        guard budgetCents > 0 else { return 0 }
        return Double(spentCents) / Double(budgetCents)
    }

    var remainingCents: Int { budgetCents - spentCents }
    var isOver: Bool { budgetCents > 0 && spentCents > budgetCents }
}

enum BudgetMath {
    static func monthInterval(containing date: Date, calendar: Calendar = .current) -> DateInterval {
        calendar.dateInterval(of: .month, for: date) ?? DateInterval(start: date, duration: 0)
    }

    static func entries(_ entries: [LedgerEntry], in interval: DateInterval) -> [LedgerEntry] {
        entries.filter { $0.date >= interval.start && $0.date < interval.end }
    }

    /// Total money spent (positive number) in the interval.
    static func spentCents(_ all: [LedgerEntry], in interval: DateInterval) -> Int {
        entries(all, in: interval)
            .filter { $0.amountCents < 0 }
            .reduce(0) { $0 + (-$1.amountCents) }
    }

    /// Total income in the interval.
    static func incomeCents(_ all: [LedgerEntry], in interval: DateInterval) -> Int {
        entries(all, in: interval)
            .filter { $0.amountCents > 0 }
            .reduce(0) { $0 + $1.amountCents }
    }

    static func statuses(
        categories: [BudgetCategory],
        entries all: [LedgerEntry],
        in interval: DateInterval
    ) -> [BudgetStatus] {
        let monthEntries = entries(all, in: interval)
        return categories.map { category in
            let spent = monthEntries
                .filter { $0.categoryId == category.id && $0.amountCents < 0 }
                .reduce(0) { $0 + (-$1.amountCents) }
            return BudgetStatus(category: category, spentCents: spent)
        }
    }
}
