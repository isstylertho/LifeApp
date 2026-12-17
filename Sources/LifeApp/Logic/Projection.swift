import Foundation

struct ProjectionPoint: Identifiable, Equatable {
    let year: Int
    let balance: Double
    var id: Int { year }
}

enum Projection {
    /// Balance after `months`, with monthly compounding and a contribution at the end of each month.
    static func balance(
        start: Double,
        monthlyContribution: Double,
        annualRatePercent: Double,
        months: Int
    ) -> Double {
        guard months > 0 else { return start }
        let r = annualRatePercent / 100 / 12
        if abs(r) < 1e-12 {
            return start + monthlyContribution * Double(months)
        }
        let growth = pow(1 + r, Double(months))
        return start * growth + monthlyContribution * (growth - 1) / r
    }

    /// One point per year from year 0 through `years`.
    static func yearly(
        start: Double,
        monthlyContribution: Double,
        annualRatePercent: Double,
        years: Int
    ) -> [ProjectionPoint] {
        guard years >= 0 else { return [] }
        return (0...years).map { year in
            ProjectionPoint(
                year: year,
                balance: balance(
                    start: start,
                    monthlyContribution: monthlyContribution,
                    annualRatePercent: annualRatePercent,
                    months: year * 12
                )
            )
        }
    }
}
