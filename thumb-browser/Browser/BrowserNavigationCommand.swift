import Foundation

struct BrowserNavigationCommand: Equatable {
    enum Action: Equatable {
        case goBack
    }

    let id: Int
    let action: Action
}
