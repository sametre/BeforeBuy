import Foundation
import SwiftData

enum SwiftDataContainer {
    static let schema = Schema([
        PurchaseEntity.self,
        AnalysisEntity.self,
        ReminderEntity.self
    ])

    static func makeModelContainer(inMemory: Bool = false) throws -> ModelContainer {
        let configuration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: inMemory)
        return try ModelContainer(for: schema, configurations: [configuration])
    }
}
