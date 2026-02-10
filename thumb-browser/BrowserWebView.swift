import SwiftUI
import WebKit

struct BrowserWebView: UIViewRepresentable {
    @Binding var url: URL
    let isScrollEnabled: Bool

    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView(frame: .zero)
        webView.scrollView.isScrollEnabled = isScrollEnabled
        webView.navigationDelegate = context.coordinator
        #if DEBUG
        webView.isInspectable = true
        #endif
        webView.load(URLRequest(url: url))
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        webView.scrollView.isScrollEnabled = isScrollEnabled
    }

    func makeCoordinator() -> Coordinator {
        Coordinator(url: $url)
    }
}

extension BrowserWebView {
    final class Coordinator: NSObject, WKNavigationDelegate {
        private let url: Binding<URL>

        init(url: Binding<URL>) {
            self.url = url
        }

        func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
            updateURL(from: webView)
        }

        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            updateURL(from: webView)
        }

        private func updateURL(from webView: WKWebView) {
            guard let newURL = webView.url else { return }
            guard normalizedURLString(newURL) != normalizedURLString(url.wrappedValue) else { return }
            url.wrappedValue = newURL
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
    }
}
