import SwiftUI

struct RootView: View {
    @StateObject private var money: MoneyStore

    init(database: AppDatabase) {
        _money = StateObject(wrappedValue: MoneyStore(database: database))
    }

    var body: some View {
        TabView {
            MoneyView(store: money)
                .tabItem { Label("Money", systemImage: "creditcard") }

            ComingSoonView(
                title: "Fitness",
                symbol: "figure.run",
                lines: ["Workout log", "Weight and measurements", "Weekly progress charts"]
            )
            .tabItem { Label("Fitness", systemImage: "figure.run") }

            ComingSoonView(
                title: "Food",
                symbol: "fork.knife",
                lines: ["Meal and calorie log", "Macros and water", "Barcode lookup"]
            )
            .tabItem { Label("Food", systemImage: "fork.knife") }

            PlanView()
                .tabItem { Label("Plan", systemImage: "chart.line.uptrend.xyaxis") }
        }
    }
}

struct ComingSoonView: View {
    let title: String
    let symbol: String
    let lines: [String]

    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                Image(systemName: symbol)
                    .font(.system(size: 48))
                    .foregroundStyle(.secondary)
                Text("Coming in the next version")
                    .font(.headline)
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(lines, id: \.self) { line in
                        Label(line, systemImage: "checkmark.circle")
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .navigationTitle(title)
        }
    }
}
