import Foundation

struct BrowserTab: Identifiable, Hashable {
    let id: UUID
    var url: URL

    init(id: UUID = UUID(), url: URL) {
        self.id = id
        self.url = url
    }

    static var blankURL: URL {
        URL(string: "about:blank") ?? URL(fileURLWithPath: "/")
    }

    static var blankTab: BrowserTab {
        BrowserTab(url: blankURL)
    }
}
