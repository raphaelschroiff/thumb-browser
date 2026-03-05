import Foundation

struct BrowserNavigationCommand: Equatable {
    enum Action: Equatable {
        case goBack
        case goForward
    }

    let id: Int
    let action: Action
}
