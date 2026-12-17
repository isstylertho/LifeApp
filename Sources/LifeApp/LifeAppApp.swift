import SwiftUI

@main
struct LifeAppApp: App {
    private let database: Result<AppDatabase, Error> = Result { try AppDatabase.makeShared() }

    var body: some Scene {
        WindowGroup {
            switch database {
            case .success(let db):
                RootView(database: db)
            case .failure(let error):
                VStack(spacing: 12) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                    Text("Could not open the database")
                        .font(.headline)
                    Text(error.localizedDescription)
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                }
                .padding()
            }
        }
    }
}
