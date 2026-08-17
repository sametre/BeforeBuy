import Foundation

struct AppEnvironment: Sendable {
    let configuration: AppConfiguration

    static let live = AppEnvironment(configuration: .live)
}
