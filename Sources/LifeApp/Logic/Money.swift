import Foundation

enum Money {
    /// Formats cents as a currency string, for example 1234 becomes "$12.34".
    static func format(cents: Int, locale: Locale = .current) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        let value = NSDecimalNumber(value: cents).dividing(by: NSDecimalNumber(value: 100))
        return formatter.string(from: value) ?? "\(cents)"
    }

    /// Formats a plain Double as a whole-dollar currency string.
    static func format(dollars: Double, locale: Locale = .current) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = locale
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: dollars)) ?? "\(dollars)"
    }

    /// Parses user text such as "12.34" or "1,200" into cents. Returns nil for invalid or negative input.
    static func parseCents(_ text: String) -> Int? {
        let cleaned = text
            .replacingOccurrences(of: ",", with: "")
            .replacingOccurrences(of: "$", with: "")
            .trimmingCharacters(in: .whitespaces)
        guard !cleaned.isEmpty,
              let value = Decimal(string: cleaned, locale: Locale(identifier: "en_US_POSIX")),
              value >= 0 else { return nil }
        var scaled = value * 100
        var rounded = Decimal()
        NSDecimalRound(&rounded, &scaled, 0, .plain)
        return NSDecimalNumber(decimal: rounded).intValue
    }
}
