import Foundation
import SwiftData

@MainActor
final class AppContainer {
    let environment: AppEnvironment
    let modelContainer: ModelContainer
    let modelContext: ModelContext
    let purchaseRepository: PurchaseRepository
    let purchaseManager: PurchaseManager

    init(
        environment: AppEnvironment,
        modelContainer: ModelContainer
    ) {
        self.environment = environment
        self.modelContainer = modelContainer
        self.modelContext = ModelContext(modelContainer)
        self.purchaseRepository = SwiftDataPurchaseRepository(context: modelContext)
        self.purchaseManager = PurchaseManager()
    }

    static func live() -> AppContainer {
        do {
            let modelContainer = try SwiftDataContainer.makeModelContainer()
            return AppContainer(environment: .live, modelContainer: modelContainer)
        } catch {
            fatalError("Could not create SwiftData container: \(error)")
        }
    }

    static func preview() -> AppContainer {
        do {
            let modelContainer = try SwiftDataContainer.makeModelContainer(inMemory: true)
            return AppContainer(environment: .live, modelContainer: modelContainer)
        } catch {
            fatalError("Could not create preview SwiftData container: \(error)")
        }
    }
}
