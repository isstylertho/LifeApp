import SwiftUI
import Charts

struct PlanView: View {
    @State private var startText = "5000"
    @State private var monthlyText = "400"
    @State private var rateText = "6"
    @State private var years = 20

    private var start: Double { Double(startText) ?? 0 }
    private var monthly: Double { Double(monthlyText) ?? 0 }
    private var rate: Double { Double(rateText) ?? 0 }

    private var points: [ProjectionPoint] {
        Projection.yearly(
            start: start,
            monthlyContribution: monthly,
            annualRatePercent: rate,
            years: years
        )
    }

    private var contributed: Double {
        start + monthly * Double(years * 12)
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Assumptions") {
                    field("Starting balance", text: $startText)
                    field("Monthly contribution", text: $monthlyText)
                    field("Annual return (%)", text: $rateText)
                    Stepper("Years: \(years)", value: $years, in: 1...50)
                }

                Section("Result") {
                    let final = points.last?.balance ?? start
                    HStack {
                        Text("Balance in \(years) years")
                        Spacer()
                        Text(Money.format(dollars: final))
                            .bold()
                            .monospacedDigit()
                    }
                    HStack {
                        Text("You contribute")
                        Spacer()
                        Text(Money.format(dollars: contributed))
                            .foregroundStyle(.secondary)
                            .monospacedDigit()
                    }
                    HStack {
                        Text("Growth")
                        Spacer()
                        Text(Money.format(dollars: final - contributed))
                            .foregroundStyle(.green)
                            .monospacedDigit()
                    }
                }

                Section("Projection") {
                    Chart(points) { point in
                        LineMark(
                            x: .value("Year", point.year),
                            y: .value("Balance", point.balance)
                        )
                    }
                    .frame(height: 220)
                }

                Section {
                    Text("A simple model with steady monthly returns. Real returns vary and are not guaranteed.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Plan")
        }
    }

    private func field(_ title: String, text: Binding<String>) -> some View {
        HStack {
            Text(title)
            Spacer()
            TextField("0", text: text)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(width: 110)
        }
    }
}
