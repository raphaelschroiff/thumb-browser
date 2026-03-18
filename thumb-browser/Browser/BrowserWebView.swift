import SwiftUI
import WebKit

struct BrowserWebView: UIViewRepresentable {
    @Binding var url: URL
    @Binding var title: String
    @Binding var canGoBack: Bool
    @Binding var canGoForward: Bool
    let navigationCommand: BrowserNavigationCommand?
    let onNavigationCommandHandled: (Int) -> Void
    let onBackNavigationCompleted: () -> Void
    let onForwardNavigationCompleted: () -> Void
    let onSnapshotCaptured: (UIImage) -> Void
    let onNavigationError: (String?) -> Void
    let onTargetBlankNavigation: (URL) -> Void
    let isScrollEnabled: Bool

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        webView.scrollView.isScrollEnabled = isScrollEnabled
        webView.navigationDelegate = context.coordinator
        webView.uiDelegate = context.coordinator
        webView.accessibilityIdentifier = "Browser.WebView"
        webView.accessibilityValue = url.absoluteString
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        #if DEBUG
        webView.isInspectable = true
        #endif
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        webView.scrollView.isScrollEnabled = isScrollEnabled
        if let navigationCommand,
           context.coordinator.lastHandledNavigationCommandID != navigationCommand.id {
            context.coordinator.handleNavigationCommand(
                navigationCommand,
                in: webView,
                onNavigationCommandHandled: onNavigationCommandHandled
            )
        }
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(
            url: $url,
            title: $title,
            canGoBack: $canGoBack,
            canGoForward: $canGoForward,
            onBackNavigationCompleted: onBackNavigationCompleted,
            onForwardNavigationCompleted: onForwardNavigationCompleted,
            onSnapshotCaptured: onSnapshotCaptured,
            onNavigationError: onNavigationError,
            onTargetBlankNavigation: onTargetBlankNavigation
        )
    }
}

extension BrowserWebView {
    final class Coordinator: NSObject, WKNavigationDelegate, WKUIDelegate {
        private let url: Binding<URL>
        private let title: Binding<String>
        private let canGoBack: Binding<Bool>
        private let canGoForward: Binding<Bool>
        private let onBackNavigationCompleted: () -> Void
        private let onForwardNavigationCompleted: () -> Void
        private let onSnapshotCaptured: (UIImage) -> Void
        private let onNavigationError: (String?) -> Void
        private let onTargetBlankNavigation: (URL) -> Void
        var lastHandledNavigationCommandID: Int?
        private var pendingBackNavigationCommandID: Int?
        private var pendingForwardNavigationCommandID: Int?

        init(
            url: Binding<URL>,
            title: Binding<String>,
            canGoBack: Binding<Bool>,
            canGoForward: Binding<Bool>,
            onBackNavigationCompleted: @escaping () -> Void,
            onForwardNavigationCompleted: @escaping () -> Void,
            onSnapshotCaptured: @escaping @Sendable (UIImage) -> Void,
            onNavigationError: @escaping (String?) -> Void,
            onTargetBlankNavigation: @escaping (URL) -> Void
        ) {
            self.url = url
            self.title = title
            self.canGoBack = canGoBack
            self.canGoForward = canGoForward
            self.onBackNavigationCompleted = onBackNavigationCompleted
            self.onForwardNavigationCompleted = onForwardNavigationCompleted
            self.onSnapshotCaptured = onSnapshotCaptured
            self.onNavigationError = onNavigationError
            self.onTargetBlankNavigation = onTargetBlankNavigation
        }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            updateURL(from: webView)
            updateTitle(from: webView)
            updateCanGoBack(from: webView)
            updateCanGoForward(from: webView)
            onNavigationError(nil)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            updateURL(from: webView)
            updateTitle(from: webView)
            updateCanGoBack(from: webView)
            updateCanGoForward(from: webView)
            if pendingBackNavigationCommandID != nil {
                pendingBackNavigationCommandID = nil
                onBackNavigationCompleted()
            }
            if pendingForwardNavigationCommandID != nil {
                pendingForwardNavigationCommandID = nil
                onForwardNavigationCompleted()
            }
            captureSnapshot(from: webView)
        }

        func webView(
            _ webView: WKWebView,
            didFail navigation: WKNavigation!,
            withError error: any Error
        ) {
            updateCanGoBack(from: webView)
            updateCanGoForward(from: webView)
            pendingBackNavigationCommandID = nil
            pendingForwardNavigationCommandID = nil
            reportNavigationErrorIfNeeded(error)
        }

        func webView(
            _ webView: WKWebView,
            didFailProvisionalNavigation navigation: WKNavigation!,
            withError error: any Error
        ) {
            updateCanGoBack(from: webView)
            updateCanGoForward(from: webView)
            pendingBackNavigationCommandID = nil
            pendingForwardNavigationCommandID = nil
            reportNavigationErrorIfNeeded(error)
        }

        // MARK: - WKUIDelegate

        func webView(
            _ webView: WKWebView,
            createWebViewWith configuration: WKWebViewConfiguration,
            for navigationAction: WKNavigationAction,
            windowFeatures: WKWindowFeatures
        ) -> WKWebView? {
            if let url = navigationAction.request.url {
                onTargetBlankNavigation(url)
            }
            return nil
        }

        func handleNavigationCommand(
            _ command: BrowserNavigationCommand,
            in webView: WKWebView,
            onNavigationCommandHandled: (Int) -> Void
        ) {
            switch command.action {
            case .goBack:
                if webView.canGoBack {
                    pendingBackNavigationCommandID = command.id
                    webView.goBack()
                } else {
                    pendingBackNavigationCommandID = nil
                }
            case .goForward:
                if webView.canGoForward {
                    pendingForwardNavigationCommandID = command.id
                    webView.goForward()
                } else {
                    pendingForwardNavigationCommandID = nil
                }
            }
            lastHandledNavigationCommandID = command.id
            onNavigationCommandHandled(command.id)
        }

        private func updateURL(from webView: WKWebView) {
            guard let newURL = webView.url else { return }
            guard normalizedURLString(newURL) != normalizedURLString(url.wrappedValue) else { return }
            url.wrappedValue = newURL
            webView.accessibilityValue = newURL.absoluteString
        }

        private func updateCanGoBack(from webView: WKWebView) {
            let updatedValue = webView.canGoBack
            guard canGoBack.wrappedValue != updatedValue else { return }
            canGoBack.wrappedValue = updatedValue
        }

        private func updateTitle(from webView: WKWebView) {
            let updatedValue = webView.title ?? ""
            guard title.wrappedValue != updatedValue else { return }
            title.wrappedValue = updatedValue
        }

        private func captureSnapshot(from webView: WKWebView) {
            let snapshotConfig = WKSnapshotConfiguration()
            let onSnapshot = onSnapshotCaptured
            webView.takeSnapshot(with: snapshotConfig) { image, _ in
                guard let image else { return }
                onSnapshot(image)
            }
        }

        private func updateCanGoForward(from webView: WKWebView) {
            let updatedValue = webView.canGoForward
            guard canGoForward.wrappedValue != updatedValue else { return }
            canGoForward.wrappedValue = updatedValue
        }

        private func normalizedURLString(_ url: URL) -> String {
            guard var components = URLComponents(url: url, resolvingAgainstBaseURL: false) else {
                return url.absoluteString
            }
            if components.path == "/" {
                components.path = ""
            }
            return components.url?.absoluteString ?? url.absoluteString
        }

        private func reportNavigationErrorIfNeeded(_ error: any Error) {
            let nsError = error as NSError
            // Skip cancelled navigations (e.g. user tapped a link before page finished)
            guard nsError.domain != NSURLErrorDomain || nsError.code != NSURLErrorCancelled else {
                return
            }
            onNavigationError(error.localizedDescription)
        }
    }
}
