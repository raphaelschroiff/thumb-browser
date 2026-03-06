# 06 — Tab Persistence

## Overview
Persist open tabs across app launches using SwiftData (or filesystem in case of thumbnails) so users never lose their browsing session.

## Data Model

### `PersistentTab` (SwiftData `@Model`)
| Property           | Type      | Notes                                    |
|--------------------|-----------|------------------------------------------|
| `id`               | `UUID`    | Matches `BrowserTab.id`                  |
| `urlString`        | `String`  | Stored as string for SwiftData safety    |
| `title`            | `String`  | Page title at time of save               |
| `sortOrder`        | `Int`     | Preserves tab ordering                   |
| `thumbnailUrl`     | `String?` | Optional URL for thumbnail               |

**Not persisted:** thumbnails, `canGoBack`/`canGoForward`, `pendingNavigationCommand`, navigation tokens, `lastNavigationError`. These are ephemeral session state rebuilt on load.

## Behavior

### Auto-save
- Save triggers on: tab opened, tab closed, tab URL changed, tab reordered, active tab changed.
- Saves are **debounced** (e.g. 1 second) to avoid excessive writes during rapid actions.
- The active tab ID is saved alongside the tab list.

### Restore on launch
- On app start, `TabPersistenceService` loads all `PersistentTab` records ordered by `sortOrder`.
- Each record is mapped to a `BrowserTab` with a fresh navigation state.
- If no persisted tabs exist (first launch or data cleared), fall back to a single blank tab.
- The previously active tab ID is restored if it still exists in the loaded set.

### Resilience
- If SwiftData fails to load (corruption, migration error), log the error and start fresh with a blank tab. Never crash.
- Invalid URLs (empty or unparseable `urlString`) are skipped during restore.

## Architecture

### `TabPersistenceService`
- A `@MainActor` class separate from `TabManager`.
- Owns the SwiftData `ModelContext`.
- Public API:
  - `save(tabs: [BrowserTab], activeTabID: UUID)` — replaces all persisted tabs.
  - `loadTabs() -> (tabs: [BrowserTab], activeTabID: UUID?)?` — returns `nil` on failure.
- `TabManager` calls the service; the service has no knowledge of `TabManager`.

### Integration with `TabManager`
- `TabManager` holds an optional `TabPersistenceService`.
- After any mutation to `tabs` or `activeTabID`, `TabManager` calls a debounced save.
- On init, `TabManager` can accept pre-loaded tabs (already works via `initialTabs`).

## Constraints
- **Device-local only.** No CloudKit sync for tabs (avoids `@Attribute(.unique)` issues and cross-device conflict complexity).
- **Thumbnail persistence to disk only.** Thumbnails are persisted to disk, not in SwiftData. Only the corresponding file paths are stored in SwiftData. Storing images in SwiftData would bloat the database.
- **No history persistence.** Only the current URL per tab is saved, not the WKWebView back/forward list.

## Testing

### Unit tests (`TabPersistenceServiceTests`)
- **Round-trip:** Save 3 tabs, load them back, verify URLs, titles, and order match.
- **Active tab restored:** Save with a specific active tab ID, load, verify it is returned.
- **Empty state:** Load with no saved data returns `nil`.
- **Invalid URL skipped:** Save a tab with an empty `urlString`, load, verify it is excluded.
- **Overwrite:** Save tabs, save a different set, load, verify only the second set exists.

### Integration
- Verify `TabManager` calls save after `openNewTab`, `closeTab`, and `switchToTab`.
- Verify app launch with persisted tabs restores the correct state.
