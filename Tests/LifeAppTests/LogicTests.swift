import XCTest
@testable import LifeApp

final class LogicTests: XCTestCase {
    private var calendar: Calendar {
        var c = Calendar(identifier: .gregorian)
        c.timeZone = TimeZone(identifier: "UTC")!
        return c
    }

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        calendar.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    func testParseCents() {
        XCTAssertEqual(Money.parseCents("12.34"), 1234)
        XCTAssertEqual(Money.parseCents("1,200"), 120000)
        XCTAssertEqual(Money.parseCents("$5"), 500)
        XCTAssertEqual(Money.parseCents("0.005"), 1)
        XCTAssertNil(Money.parseCents(""))
        XCTAssertNil(Money.parseCents("abc"))
        XCTAssertNil(Money.parseCents("-3"))
    }

    func testFormatCents() {
        let text = Money.format(cents: 1234, locale: Locale(identifier: "en_US"))
        XCTAssertEqual(text, "$12.34")
    }

    func testMonthTotalsIgnoreOtherMonths() {
        let interval = BudgetMath.monthInterval(containing: date(2026, 12, 17), calendar: calendar)
        let entries = [
            LedgerEntry(id: 1, date: date(2026, 12, 1), amountCents: -2500, note: "", categoryId: 1),
            LedgerEntry(id: 2, date: date(2026, 12, 31), amountCents: -1000, note: "", categoryId: 1),
            LedgerEntry(id: 3, date: date(2026, 11, 30), amountCents: -9999, note: "", categoryId: 1),
            LedgerEntry(id: 4, date: date(2026, 12, 15), amountCents: 300000, note: "", categoryId: 7),
        ]
        XCTAssertEqual(BudgetMath.spentCents(entries, in: interval), 3500)
        XCTAssertEqual(BudgetMath.incomeCents(entries, in: interval), 300000)
    }

    func testBudgetStatus() {
        let interval = BudgetMath.monthInterval(containing: date(2026, 12, 17), calendar: calendar)
        let groceries = BudgetCategory(id: 1, name: "Groceries", symbol: "cart", monthlyBudgetCents: 10000)
        let entries = [
            LedgerEntry(id: 1, date: date(2026, 12, 3), amountCents: -6000, note: "", categoryId: 1),
            LedgerEntry(id: 2, date: date(2026, 12, 9), amountCents: -5000, note: "", categoryId: 1),
        ]
        let status = BudgetMath.statuses(categories: [groceries], entries: entries, in: interval)[0]
        XCTAssertEqual(status.spentCents, 11000)
        XCTAssertEqual(status.remainingCents, -1000)
        XCTAssertTrue(status.isOver)
        XCTAssertEqual(status.fraction, 1.1, accuracy: 0.0001)
    }

    func testProjectionWithoutInterest() {
        XCTAssertEqual(
            Projection.balance(start: 1000, monthlyContribution: 100, annualRatePercent: 0, months: 12),
            2200,
            accuracy: 0.001
        )
    }

    func testProjectionWithInterest() {
        // 100 a month at 12% a year (1% a month) for 12 months.
        XCTAssertEqual(
            Projection.balance(start: 0, monthlyContribution: 100, annualRatePercent: 12, months: 12),
            1268.25,
            accuracy: 0.01
        )
    }

    func testYearlyPointsCount() {
        let points = Projection.yearly(start: 0, monthlyContribution: 50, annualRatePercent: 5, years: 10)
        XCTAssertEqual(points.count, 11)
        XCTAssertEqual(points.first?.balance, 0)
    }

    func testDatabaseSeedAndInsert() throws {
        let database = try AppDatabase.makeInMemory()
        let count = try database.dbQueue.read { db in try BudgetCategory.fetchCount(db) }
        XCTAssertEqual(count, 8)
    }
}
