# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

This is a native macOS menu bar application called "Hypermac" that adds features found in Omarchy Linux and Hyprland such as window management and global keybindings. Built with SwiftUI as a background service with no dock icon, using the new Swift Testing framework introduced in iOS 18. The app should run entirely in the background with only a menu bar icon for user interaction.

## Project Documentation

- `docs/PROJECT.md` - Comprehensive design and implementation plan for building a Hyprland-like window manager overlay for macOS using only Apple-official APIs. Contains detailed feature mapping, architecture, implementation phases, and API references.
- `docs/HYPRLAND_LOGIC_ANALYSIS.md` - Analysis of window management logic in Omarchy and Hyprland, explaining how tiling layouts work, focus management, window rules, and keyboard shortcuts. Essential reading for understanding the target behavior to replicate.

## Project Structure

- `Hypermac/` - Main application source code
  - `HypermacApp.swift` - App entry point with `@main` attribute
  - `ContentView.swift` - Main UI view with basic Hello World content
  - `Hypermac.entitlements` - App sandbox entitlements (read-only file access)
  - `Assets.xcassets/` - App icons, accent colors, and image assets
- `HypermacTests/` - Unit tests using Swift Testing framework
- `HypermacUITests/` - UI tests using XCTest framework
- `Hypermac.xcodeproj/` - Xcode project configuration

## Development Commands

### Building

```bash
# Build the app (iOS Simulator)
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=iOS Simulator,name=iPhone 15' build

# Build for macOS
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=macOS' build
```

### Testing

```bash
# Run unit tests
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=iOS Simulator,name=iPhone 15' test

# Run only unit tests (excluding UI tests)
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:HypermacTests test

# Run only UI tests
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:HypermacUITests test
```

### Code Analysis

```bash
# Analyze code for issues
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=iOS Simulator,name=iPhone 15' analyze
```

## Testing Framework

The project uses Swift Testing (new in iOS 18/Xcode 16) rather than XCTest for unit tests. Key differences:

- Uses `@Test` attribute instead of test method naming convention
- Uses `#expect(...)` for assertions instead of `XCTAssert`
- Import `Testing` framework instead of `XCTest` for unit tests
- UI tests still use XCTest framework

## App Configuration

- **Menu Bar Application**: No dock icon, background service only (`LSUIElement = true`)
- The app is sandboxed with entitlements for read-only file access
- Supports macOS deployment target only (not iOS)
- Uses SwiftUI for minimal UI components (menu bar interface)
- Architecture: Background service with NSStatusItem menu bar integration
- No persistent windows - all interaction through menu bar dropdown
