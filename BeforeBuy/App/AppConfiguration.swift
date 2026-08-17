import Foundation

struct AppConfiguration: Sendable {
    let appGroupIdentifier: String

    static let live = AppConfiguration(
        appGroupIdentifier: WidgetConstants.appGroupIdentifier
    )
}
