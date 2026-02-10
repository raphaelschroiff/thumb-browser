import SwiftUI

struct BrowserTabView: View {
    @Binding var url: URL
    let isScrollEnabled: Bool

    var body: some View {
        BrowserWebView(url: $url, isScrollEnabled: isScrollEnabled)
            .ignoresSafeArea()
    }
}
