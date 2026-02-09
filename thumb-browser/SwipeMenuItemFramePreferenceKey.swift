import SwiftUI

struct SwipeMenuItemFramePreferenceKey: PreferenceKey {
    static var defaultValue: [SwipeMenuItem.ID: CGRect] = [:]

    static func reduce(value: inout [SwipeMenuItem.ID: CGRect], nextValue: () -> [SwipeMenuItem.ID: CGRect]) {
        value.merge(nextValue(), uniquingKeysWith: { $1 })
    }
}
