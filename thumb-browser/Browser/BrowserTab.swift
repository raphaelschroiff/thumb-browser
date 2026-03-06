import Foundation
import UIKit

struct BrowserTab: Identifiable {
    let id: UUID
    var url: URL
    var title: String = ""
    var thumbnail: UIImage?
    var canGoBack: Bool = false
    var canGoForward: Bool = false
    var pendingNavigationCommand: BrowserNavigationCommand?
    var navigationCommandSequence: Int = 0
    var backSuccessToken: Int = 0
    var forwardSuccessToken: Int = 0
    var lastNavigationError: String?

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
