import Foundation

struct CaptureItem: Identifiable, Codable, Hashable, Sendable {
    let id: UUID
    var createdAt: Date
    var source: CaptureSource
    var imageFilename: String?
    var url: URL?
    var importedAt: Date?

    init(
        id: UUID = UUID(),
        createdAt: Date = Date(),
        source: CaptureSource,
        imageFilename: String? = nil,
        url: URL? = nil,
        importedAt: Date? = nil
    ) {
        self.id = id
        self.createdAt = createdAt
        self.source = source
        self.imageFilename = imageFilename
        self.url = url
        self.importedAt = importedAt
    }
}
