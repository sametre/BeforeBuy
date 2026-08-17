import Foundation

nonisolated enum BeforeBuyDeepLink: Hashable, Sendable {
    case home, analyze, history, purchase(UUID), upcoming, subscriptions, returns, trials

    nonisolated var url: URL {
        var components = URLComponents()
        components.scheme = "beforebuy"
        switch self {
        case .home: components.host = "home"
        case .analyze: components.host = "analyze"
        case .history: components.host = "history"
        case .purchase(let id):
            components.host = "purchase"
            components.path = "/\(id.uuidString.lowercased())"
        case .upcoming: components.host = "upcoming"
        case .subscriptions: components.host = "subscriptions"
        case .returns: components.host = "returns"
        case .trials: components.host = "trials"
        }
        return components.url!
    }

    nonisolated init?(url: URL) {
        guard url.scheme == "beforebuy", let host = url.host else { return nil }
        switch host {
        case "home": self = .home
        case "analyze": self = .analyze
        case "history": self = .history
        case "upcoming": self = .upcoming
        case "subscriptions": self = .subscriptions
        case "returns": self = .returns
        case "trials": self = .trials
        case "purchase":
            guard let id = UUID(uuidString: url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))) else { return nil }
            self = .purchase(id)
        default: return nil
        }
    }
}
