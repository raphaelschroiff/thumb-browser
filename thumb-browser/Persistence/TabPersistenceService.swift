import Foundation
import SwiftData
import UIKit

/// Handles saving and loading browser tabs to/from SwiftData.
@MainActor
final class TabPersistenceService {
    let modelContext: ModelContext

    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }

    // MARK: - Save

    /// Saves all tabs and the active tab ID. Uses a delete-all + insert pattern.
    func save(tabs: [BrowserTab], activeTabID: UUID) {
        // Delete existing tabs
        do {
            try modelContext.delete(model: PersistentTab.self)
            try modelContext.delete(model: PersistentActiveTab.self)
        } catch {
            return
        }

        // Insert tabs with sort order
        let validIDs = Set(tabs.map(\.id))
        for (index, tab) in tabs.enumerated() {
            // Skip blank tabs (about:blank with no title)
            let urlString = tab.url.absoluteString
            if urlString == "about:blank" && tab.title.isEmpty {
                continue
            }

            let thumbnailPath: String?
            if let thumbnail = tab.thumbnail {
                thumbnailPath = ThumbnailStore.save(thumbnail, for: tab.id)
            } else {
                thumbnailPath = nil
            }

            let persistentTab = PersistentTab(
                id: tab.id,
                urlString: urlString,
                title: tab.title,
                sortOrder: index,
                thumbnailPath: thumbnailPath
            )
            modelContext.insert(persistentTab)
        }

        // Save active tab ID
        let activeTab = PersistentActiveTab(activeTabID: activeTabID)
        modelContext.insert(activeTab)

        do {
            try modelContext.save()
        } catch {
            // Save failed silently — next debounce cycle will retry
        }

        // Prune orphaned thumbnail files
        ThumbnailStore.pruneOrphans(keeping: validIDs)
    }

    // MARK: - Load

    /// Loads persisted tabs and active tab ID. Returns `nil` on failure or empty state.
    func loadTabs() -> (tabs: [BrowserTab], activeTabID: UUID?)? {
        let descriptor = FetchDescriptor<PersistentTab>(
            sortBy: [SortDescriptor(\.sortOrder)]
        )

        let persistentTabs: [PersistentTab]
        do {
            persistentTabs = try modelContext.fetch(descriptor)
        } catch {
            return nil
        }

        guard !persistentTabs.isEmpty else { return nil }

        let tabs: [BrowserTab] = persistentTabs.compactMap { persistent in
            guard let url = URL(string: persistent.urlString) else { return nil }

            var tab = BrowserTab(id: persistent.id, url: url)
            tab.title = persistent.title

            if let thumbnailPath = persistent.thumbnailPath {
                tab.thumbnail = ThumbnailStore.load(filename: thumbnailPath)
            }

            return tab
        }

        guard !tabs.isEmpty else { return nil }

        // Load active tab ID
        let activeDescriptor = FetchDescriptor<PersistentActiveTab>()
        let activeTabID: UUID?
        if let activeRecord = try? modelContext.fetch(activeDescriptor).first {
            // Validate that the active tab ID exists in loaded tabs
            if tabs.contains(where: { $0.id == activeRecord.activeTabID }) {
                activeTabID = activeRecord.activeTabID
            } else {
                activeTabID = nil
            }
        } else {
            activeTabID = nil
        }

        return (tabs: tabs, activeTabID: activeTabID)
    }
}
