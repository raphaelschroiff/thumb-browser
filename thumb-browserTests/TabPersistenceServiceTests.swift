import Foundation
import SwiftData
import Testing
@testable import thumb_browser

@MainActor
struct TabPersistenceServiceTests {

    private func makeInMemoryContainer() -> ModelContainer {
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        return try! ModelContainer(
            for: PersistentTab.self, PersistentActiveTab.self,
            configurations: config
        )
    }

    @Test func roundTripSavesAndRestoresTabs() async throws {
        let container = makeInMemoryContainer()
        let service = TabPersistenceService(modelContext: container.mainContext)

        var tab1 = BrowserTab(url: URL(string: "https://apple.com")!)
        tab1.title = "Apple"
        var tab2 = BrowserTab(url: URL(string: "https://google.com")!)
        tab2.title = "Google"
        var tab3 = BrowserTab(url: URL(string: "https://github.com")!)
        tab3.title = "GitHub"
        let tabs = [tab1, tab2, tab3]

        service.save(tabs: tabs, activeTabID: tab2.id)

        let result = service.loadTabs()
        #expect(result != nil)
        #expect(result?.tabs.count == 3)
        #expect(result?.tabs[0].url.absoluteString == "https://apple.com")
        #expect(result?.tabs[0].title == "Apple")
        #expect(result?.tabs[1].url.absoluteString == "https://google.com")
        #expect(result?.tabs[1].title == "Google")
        #expect(result?.tabs[2].url.absoluteString == "https://github.com")
        #expect(result?.tabs[2].title == "GitHub")
    }

    @Test func activeTabIsRestored() async throws {
        let container = makeInMemoryContainer()
        let service = TabPersistenceService(modelContext: container.mainContext)

        let tabs = [
            BrowserTab(url: URL(string: "https://apple.com")!),
            BrowserTab(url: URL(string: "https://google.com")!)
        ]

        service.save(tabs: tabs, activeTabID: tabs[1].id)

        let result = service.loadTabs()
        #expect(result?.activeTabID == tabs[1].id)
    }

    @Test func emptyStateReturnsNil() async throws {
        let container = makeInMemoryContainer()
        let service = TabPersistenceService(modelContext: container.mainContext)

        let result = service.loadTabs()
        #expect(result == nil)
    }

    @Test func invalidURLIsSkipped() async throws {
        let container = makeInMemoryContainer()
        let service = TabPersistenceService(modelContext: container.mainContext)

        let validTab = PersistentTab(
            id: UUID(),
            urlString: "https://apple.com",
            title: "Apple",
            sortOrder: 0
        )
        let invalidTab = PersistentTab(
            id: UUID(),
            urlString: "not a valid url :///",
            title: "Bad",
            sortOrder: 1
        )

        service.modelContext.insert(validTab)
        service.modelContext.insert(invalidTab)
        try service.modelContext.save()

        let result = service.loadTabs()
        #expect(result != nil)
        #expect(result?.tabs.count == 1)
        #expect(result?.tabs[0].title == "Apple")
    }

    @Test func overwriteReplacesPreviousData() async throws {
        let container = makeInMemoryContainer()
        let service = TabPersistenceService(modelContext: container.mainContext)

        let firstTabs = [
            BrowserTab(url: URL(string: "https://apple.com")!),
            BrowserTab(url: URL(string: "https://google.com")!)
        ]
        service.save(tabs: firstTabs, activeTabID: firstTabs[0].id)

        let secondTabs = [
            BrowserTab(url: URL(string: "https://github.com")!)
        ]
        service.save(tabs: secondTabs, activeTabID: secondTabs[0].id)

        let result = service.loadTabs()
        #expect(result?.tabs.count == 1)
        #expect(result?.tabs[0].url.absoluteString == "https://github.com")
        #expect(result?.activeTabID == secondTabs[0].id)
    }
}
