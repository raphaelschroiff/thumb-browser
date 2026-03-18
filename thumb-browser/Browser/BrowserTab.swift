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
    /// The ID of the tab that opened this tab via target="_blank".
    var openerTabID: UUID?

    init(id: UUID = UUID(), url: URL, openerTabID: UUID? = nil) {
        self.id = id
        self.url = url
        self.openerTabID = openerTabID
    }

    static var blankURL: URL {
        URL(string: "about:blank") ?? URL(fileURLWithPath: "/")
    }

    static var blankTab: BrowserTab {
        BrowserTab(url: blankURL)
    }
}
