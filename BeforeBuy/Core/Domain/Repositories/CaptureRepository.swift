import Foundation

@MainActor
protocol CaptureRepository: AnyObject {
    func fetchPendingCaptures() async throws -> [CaptureItem]
    func markImported(id: UUID) async throws
}
