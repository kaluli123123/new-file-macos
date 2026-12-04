import Foundation

struct HandoffRequest: Equatable, Sendable {
    private static let scheme = "local-finder-new-file"
    let path: String
    let fromItem: Bool

    init(path: String, fromItem: Bool) {
        self.path = path
        self.fromItem = fromItem
    }

    var url: URL? {
        guard Self.isValid(path: path) else { return nil }
        var components = URLComponents()
        components.scheme = Self.scheme
        components.host = "create"
        components.queryItems = [
            URLQueryItem(name: "path", value: path),
            URLQueryItem(name: "source", value: fromItem ? "item" : "background"),
        ]
        return components.url
    }

    init?(url: URL) {
        guard let components = URLComponents(url: url, resolvingAgainstBaseURL: false),
              components.scheme == Self.scheme, components.host == "create",
              components.user == nil, components.password == nil, components.port == nil,
              components.path.isEmpty, components.fragment == nil,
              let items = components.queryItems, items.count == 2,
              let path = items.first(where: { $0.name == "path" })?.value, Self.isValid(path: path),
              let source = items.first(where: { $0.name == "source" })?.value,
              source == "item" || source == "background"
        else { return nil }
        self.init(path: path, fromItem: source == "item")
    }

    private static func isValid(path: String) -> Bool {
        path.hasPrefix("/") && !path.utf8.contains(0)
    }
}
