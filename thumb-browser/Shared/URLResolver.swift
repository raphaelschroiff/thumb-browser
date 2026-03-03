import Foundation

struct URLResolver {
    static func resolve(_ input: String) -> URL? {
        guard !input.isEmpty else { return nil }

        if let url = URL(string: input), url.scheme != nil {
            return url
        }

        if isLikelyURL(input) {
            return URL(string: "https://\(input)")
        }

        return searchURL(for: input)
    }

    static func isLikelyURL(_ input: String) -> Bool {
        let hasSpace = input.contains(" ")
        let hasDot = input.contains(".")
        return hasDot && !hasSpace
    }

    static func searchURL(for query: String) -> URL? {
        var components = URLComponents()
        components.scheme = "https"
        components.host = "www.google.com"
        components.path = "/search"
        components.queryItems = [
            URLQueryItem(name: "q", value: query)
        ]
        return components.url
    }
}
