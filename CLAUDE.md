# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
This is a native macOS application called "Hyprapple" that adds features found in Omarchy Linux and Hyprland such as window management and global keybindings. Built with SwiftUI and currently starting from the standard Hello World template, using the new Swift Testing framework introduced in iOS 18.

## Project Structure
- `Hyprapple/` - Main application source code
  - `HyprappleApp.swift` - App entry point with `@main` attribute
  - `ContentView.swift` - Main UI view with basic Hello World content
  - `Hyprapple.entitlements` - App sandbox entitlements (read-only file access)
  - `Assets.xcassets/` - App icons, accent colors, and image assets
- `HyprappleTests/` - Unit tests using Swift Testing framework
- `HyprappleUITests/` - UI tests using XCTest framework
- `Hyprapple.xcodeproj/` - Xcode project configuration

## Development Commands

### Building
```bash
# Build the app (iOS Simulator)
xcodebuild -project Hyprapple.xcodeproj -scheme Hyprapple -destination 'platform=iOS Simulator,name=iPhone 15' build

# Build for macOS
xcodebuild -project Hyprapple.xcodeproj -scheme Hyprapple -destination 'platform=macOS' build
```

### Testing
```bash
# Run unit tests
xcodebuild -project Hyprapple.xcodeproj -scheme Hyprapple -destination 'platform=iOS Simulator,name=iPhone 15' test

# Run only unit tests (excluding UI tests)
xcodebuild -project Hyprapple.xcodeproj -scheme Hyprapple -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:HyprappleTests test

# Run only UI tests
xcodebuild -project Hyprapple.xcodeproj -scheme Hyprapple -destination 'platform=iOS Simulator,name=iPhone 15' -only-testing:HyprappleUITests test
```

### Code Analysis
```bash
# Analyze code for issues
xcodebuild -project Hyprapple.xcodeproj -scheme Hyprapple -destination 'platform=iOS Simulator,name=iPhone 15' analyze
```

## Testing Framework
The project uses Swift Testing (new in iOS 18/Xcode 16) rather than XCTest for unit tests. Key differences:
- Uses `@Test` attribute instead of test method naming convention
- Uses `#expect(...)` for assertions instead of `XCTAssert`
- Import `Testing` framework instead of `XCTest` for unit tests
- UI tests still use XCTest framework

## App Configuration
- The app is sandboxed with entitlements for read-only file access
- Supports both iOS and macOS deployment targets
- Uses SwiftUI for the user interface
- Standard iOS/macOS app structure with WindowGroup scene