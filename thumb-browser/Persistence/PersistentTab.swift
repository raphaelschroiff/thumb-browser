import Foundation
import SwiftData

@Model
final class PersistentTab {
    @Attribute(.unique) var id: UUID
    var urlString: String
    var title: String
    var sortOrder: Int
    var thumbnailPath: String?

    init(id: UUID, urlString: String, title: String, sortOrder: Int, thumbnailPath: String? = nil) {
        self.id = id
        self.urlString = urlString
        self.title = title
        self.sortOrder = sortOrder
        self.thumbnailPath = thumbnailPath
    }
}
