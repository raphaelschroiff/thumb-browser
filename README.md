# Thumb Browser

A mobile web browser for iPhone, designed to be used comfortably with one hand. Built with SwiftUI and targeting iOS 18+.

## Features

- **Thumb-friendly navigation** — swipe from the left or right edge to reveal contextual menus for back, forward, new tab, and more


## Development

This project is done with Claude Code and OpenAI Codex. Feature specifications are written in Markdown files in the `specs/` directory. Each feature specification includes detailed requirements that guide the implementation.

## Architecture

The project is written in Swift 6.2 using SwiftUI and `@Observable` for state management. There are no third-party dependencies.

```
thumb-browser/
  App/           — App entry point and root ContentView
  Browser/       — Core browser: web view, view model, tab model, navigation commands
  SwipeMenu/     — Edge-swipe menu: container, items, layout, view model
  NewTab/        — New-tab overlay: address bar, background
  AllTabs/       — Tab overview grid and tab cell views
  Persistence/   — Tab persistence and thumbnail storage
  Shared/        — Reusable utilities (URLResolver)
```

## Requirements

- Xcode 26+
- iOS 18.0+ deployment target
- iOS 18.2 simulator (for running tests)

## Getting Started

1. Clone the repository
2. Open `thumb-browser.xcworkspace` in Xcode
3. Select a simulator or device and run the `thumb-browser` scheme

## Running Tests

Unit tests use the Swift Testing framework; UI tests use XCTest.

```bash
# Unit tests
xcodebuild test -scheme thumb-browser -destination 'platform=iOS Simulator,name=iPhone 16,OS=26.2' -only-testing:thumb-browserTests

# UI tests
xcodebuild test -scheme thumb-browser -destination 'platform=iOS Simulator,name=iPhone 16,OS=26.2' -only-testing:thumb-browserUITests
```
