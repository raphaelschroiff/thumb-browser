import Foundation
import SwiftData

@Model
final class PersistentActiveTab {
    var activeTabID: UUID

    init(activeTabID: UUID) {
        self.activeTabID = activeTabID
    }
}
