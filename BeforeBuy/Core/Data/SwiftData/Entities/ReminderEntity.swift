import Foundation
import SwiftData

@Model
final class ReminderEntity {
    @Attribute(.unique) var id: UUID
    var purchaseID: UUID
    var fireDate: Date
    var title: String
    var body: String
    var createdAt: Date

    init(
        id: UUID = UUID(),
        purchaseID: UUID,
        fireDate: Date,
        title: String,
        body: String,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.purchaseID = purchaseID
        self.fireDate = fireDate
        self.title = title
        self.body = body
        self.createdAt = createdAt
    }
}
