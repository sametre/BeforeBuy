import Foundation

nonisolated struct WidgetDataStore {
    private let fileManager: FileManager
    private let containerURL: URL?

    nonisolated init(fileManager: FileManager = .default, containerURL: URL? = nil) {
        self.fileManager = fileManager
        self.containerURL = containerURL ?? fileManager.containerURL(forSecurityApplicationGroupIdentifier: WidgetConstants.appGroupIdentifier)
    }

    nonisolated func load() -> WidgetSnapshot {
        guard let url = snapshotURL,
              let data = try? Data(contentsOf: url),
              let snapshot = try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
        else { return .empty }
        return snapshot
    }

    nonisolated func save(_ snapshot: WidgetSnapshot) throws {
        guard let url = snapshotURL else { throw CocoaError(.fileNoSuchFile) }
        let data = try JSONEncoder().encode(snapshot)
        try data.write(to: url, options: [.atomic, .completeFileProtectionUnlessOpen])
    }

    nonisolated private var snapshotURL: URL? {
        containerURL?.appendingPathComponent(WidgetConstants.snapshotFilename, isDirectory: false)
    }
}
