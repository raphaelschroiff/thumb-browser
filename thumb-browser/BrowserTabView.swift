import SwiftUI

struct BrowserTabView: View {
    @Binding var url: URL
    @Binding var canGoBack: Bool
    let navigationCommand: BrowserNavigationCommand?
    let onNavigationCommandHandled: (Int) -> Void
    let onBackNavigationCompleted: () -> Void
    let isScrollEnabled: Bool

    var body: some View {
        BrowserWebView(
            url: $url,
            canGoBack: $canGoBack,
            navigationCommand: navigationCommand,
            onNavigationCommandHandled: onNavigationCommandHandled,
            onBackNavigationCompleted: onBackNavigationCompleted,
            isScrollEnabled: isScrollEnabled
        )
            .ignoresSafeArea()
    }
}
