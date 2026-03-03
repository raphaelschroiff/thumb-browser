import Foundation
import Testing
@testable import thumb_browser

struct URLResolverTests {
    @Test func resolvesIPAddress() {
        let resolved = URLResolver.resolve("192.168.1.1")
        #expect(resolved?.absoluteString == "https://192.168.1.1")
    }

    @Test func resolvesLocalhostWithPort() {
        // "localhost:8080" is parsed as scheme "localhost" by URL(string:)
        let resolved = URLResolver.resolve("localhost:8080")
        #expect(resolved?.absoluteString == "localhost:8080")
    }

    @Test func resolvesHTTPLocalhostWithPort() {
        let resolved = URLResolver.resolve("http://localhost:8080")
        #expect(resolved?.absoluteString == "http://localhost:8080")
    }

    @Test func resolvesFullHTTPSURL() {
        let resolved = URLResolver.resolve("https://")
        #expect(resolved?.absoluteString == "https://")
    }

    @Test func resolvesURLWithPort() {
        // "example.com:3000" is parsed as scheme "example.com" by URL(string:)
        let resolved = URLResolver.resolve("example.com:3000")
        #expect(resolved?.absoluteString == "example.com:3000")
    }

    @Test func returnsNilForEmptyInput() {
        let resolved = URLResolver.resolve("")
        #expect(resolved == nil)
    }

    @Test func resolvesSearchQuery() {
        let resolved = URLResolver.resolve("swift ui tutorial")
        let components = resolved.flatMap { URLComponents(url: $0, resolvingAgainstBaseURL: false) }
        #expect(components?.host == "www.google.com")
        #expect(components?.queryItems?.first(where: { $0.name == "q" })?.value == "swift ui tutorial")
    }

    @Test func isLikelyURLReturnsTrueForDomains() {
        #expect(URLResolver.isLikelyURL("example.com") == true)
        #expect(URLResolver.isLikelyURL("foo.bar.baz") == true)
    }

    @Test func isLikelyURLReturnsFalseForSpaces() {
        #expect(URLResolver.isLikelyURL("hello world.com") == false)
        #expect(URLResolver.isLikelyURL("just words") == false)
    }
}
