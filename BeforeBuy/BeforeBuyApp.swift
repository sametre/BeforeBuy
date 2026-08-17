import SwiftUI
import SwiftData

@main
struct BeforeBuyApp: App {
    @MainActor private let container = AppContainer.live()

    var body: some Scene {
        WindowGroup {
            RootView(container: container)
        }
        .modelContainer(container.modelContainer)
    }
}
