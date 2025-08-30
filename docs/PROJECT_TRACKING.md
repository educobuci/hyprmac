# Hypermac Project Tracking

A comprehensive development roadmap for building a Hyprland-like window management overlay for macOS using SwiftUI and Apple's official APIs.

## Project Status Overview

**Current State**: Window discovery system implemented, but app shows as regular window (needs menu bar conversion)
**Target**: Background menu bar window manager with tiling layouts, global hotkeys, and Hyprland-inspired workflow
**Architecture**: Menu bar application with no dock icon, minimal UI, runs entirely in background

---

## Work Blocks

### 🔧 Block 1: Core Window Management
**Priority**: Critical | **Status**: Not Started

Foundation for discovering, tracking, and manipulating windows across the system.

#### Tasks
- [ ] **Window Discovery System**
  - Implement `CGWindowListCopyWindowInfo` wrapper for system-wide window enumeration
  - Create data models for window metadata (PID, bounds, level, title)
  - Add window filtering logic (exclude system/hidden windows)

- [ ] **Accessibility Integration** 
  - Request Accessibility permissions with `AXIsProcessTrustedWithOptions`
  - Implement AX element creation and manipulation wrapper
  - Add window positioning/resizing via `kAXPositionAttribute`/`kAXSizeAttribute`
  - Create AX observer system for window lifecycle events (`kAXWindowCreatedNotification`)

- [ ] **Window State Management**
  - Build bidirectional maps: CGWindowID ↔ AXUIElement ↔ (bundleID, PID)
  - Implement window tracking across app launches/closes
  - Add window state persistence for position/size memory

#### APIs & References
- `CGWindowListCopyWindowInfo` ([Apple Developer](https://developer.apple.com/documentation/coregraphics/cgwindowlistcopywindowinfo%28_%3A_%3A%29))
- `AXUIElementSetAttributeValue` ([Apple Developer](https://developer.apple.com/documentation/applicationservices/1460434-axuielementsetattributevalue))
- `AXObserverAddNotification` ([Apple Developer](https://developer.apple.com/documentation/applicationservices/1462089-axobserveraddnotification))

---

### ⌨️ Block 2: Keybinding System  
**Priority**: Critical | **Status**: Basic Implementation

Expand beyond current iTerm opener to full global hotkey system.

#### Tasks
- [ ] **Global Hotkey Engine**
  - Implement `CGEventTapCreate` wrapper for system-wide keyboard capture
  - Create configurable hotkey registry (JSON/Plist based)
  - Add hotkey conflict detection and resolution
  - Build dispatch system for hotkey → action mapping

- [ ] **Keybinding Configuration**
  - Design configuration file format for user-defined shortcuts
  - Implement runtime keybinding modification
  - Add validation for key combinations and conflicts
  - Create backup/restore for keybinding configs

- [ ] **Action Dispatch System**
  - Map hotkeys to window management actions (focus, move, resize, swap)
  - Implement layout manipulation actions (orientation toggle, split ratios)
  - Add application control actions (launch, activate, close)

#### APIs & References  
- `CGEventTapCreate` ([Apple Developer](https://developer.apple.com/documentation/coregraphics/cgevent/tapcreate%28tap%3Aplace%3Aoptions%3Aeventsofinterest%3Acallback%3Auserinfo%3A%29))
- Event handling patterns from existing keybinding manager

---

### 🏗️ Block 3: Layout Engines
**Priority**: High | **Status**: Not Started  

Core tiling algorithms inspired by Hyprland's Dwindle and Master layouts.

#### Tasks
- [ ] **Master-Stack Layout**
  - Implement configurable master/stack ratio system
  - Add orientation support (left/right/top/bottom master)
  - Create dynamic master count adjustment
  - Handle window addition/removal with reflow

- [ ] **BSP (Dwindle-like) Layout**  
  - Build binary space partitioning tree structure
  - Implement automatic split direction based on container aspect ratio
  - Add manual split direction override capability
  - Create tree rebalancing on window add/remove

- [ ] **Layout Management**
  - Per-monitor layout state management
  - Layout switching and persistence
  - Gap configuration and application
  - Snap-to-grid and margin handling with `NSScreen.visibleFrame`

#### APIs & References
- `NSScreen.visibleFrame` ([Apple Developer](https://developer.apple.com/documentation/AppKit/NSScreen/visibleFrame))
- Binary tree algorithms for BSP implementation
- Hyprland layout logic from `HYPRLAND_LOGIC_ANALYSIS.md`

---

### 🎯 Block 4: Focus & Navigation
**Priority**: High | **Status**: Not Started

Directional focus movement and window swapping system.

#### Tasks
- [ ] **Focus Tracking**
  - Monitor current focused window via `kAXFocusedWindowAttribute`
  - Implement focus change detection and state updates
  - Handle focus edge cases (minimized, hidden, closed windows)

- [ ] **Directional Navigation**
  - Build spatial window relationship graph
  - Implement nearest-neighbor search for directional focus
  - Add focus wrap-around behavior configuration
  - Create focus history and back/forward navigation

- [ ] **Window Swapping**
  - Implement positional window swapping in layout tree
  - Add smooth window position transitions
  - Handle swap operations across different layout types
  - Create undo/redo capability for window operations

#### APIs & References
- `kAXFocusedWindowAttribute` ([Apple Developer](https://developer.apple.com/documentation/applicationservices/kaxfocusedwindowattribute))
- `NSRunningApplication.activate` ([Apple Developer](https://developer.apple.com/documentation/appkit/nsrunningapplication/activate%28options%3A%29))

---

### 📋 Block 5: Rules Engine
**Priority**: Medium | **Status**: Not Started

Declarative window behavior configuration system.

#### Tasks
- [ ] **Rule Definition System**
  - Design rule matching syntax (bundle ID, window title, size criteria)
  - Implement rule priority and conflict resolution
  - Create rule validation and error reporting
  - Add rule import/export functionality

- [ ] **Window Rules Implementation**
  - Float/tile state rules per application
  - Monitor assignment rules
  - Size and position constraints
  - Window grouping and tagging rules

- [ ] **Workspace Rules**
  - Per-monitor layout preferences  
  - Gap and margin overrides
  - Focus behavior customization
  - Application launching preferences

#### APIs & References
- Bundle identifier matching via `NSRunningApplication.bundleIdentifier`
- Window title access (requires Screen Recording permission)
- Rule pattern matching from Hyprland documentation

---

### 🎮 Block 6: UI & System Integration
**Priority**: High | **Status**: Needs Menu Bar Conversion  

Background menu bar application with no dock icon and minimal UI.

#### Tasks  
- [ ] **Menu Bar Application Architecture** ⚠️ **CRITICAL**
  - Convert from regular app to background-only menu bar app
  - Remove dock icon (`LSUIElement = true` in Info.plist)
  - Replace WindowGroup with background service
  - Implement `NSStatusItem` menu bar icon with custom/placeholder icon

- [ ] **Menu Bar Interface**
  - Create dropdown menu for essential controls (Enable/Disable, Quit)
  - Add layout switching submenu (Master, BSP, Float)  
  - Show current status (active layout, managed windows count)
  - Quick access to window operations and rules

- [ ] **Settings Window (Optional)**
  - Detached settings window that opens from menu bar
  - Configuration UI for keybindings, layouts, rules
  - Visual layout preview and editing
  - Import/export settings functionality
  - Should be hidden when not needed (not always visible)

- [ ] **Permissions & Setup**
  - Menu bar guided setup flow for Accessibility permissions
  - Add Screen Recording permission request (optional, for window titles)
  - Implement diagnostic tools accessible from menu bar
  - Status indicators for permission state

#### APIs & References
- `NSStatusBar` ([Apple Developer](https://developer.apple.com/documentation/appkit/nsstatusbar))
- `AXIsProcessTrustedWithOptions` ([Apple Developer](https://developer.apple.com/documentation/applicationservices/1459186-axisprocesstrustedwithoptions))

---

### 🚀 Block 7: Advanced Features
**Priority**: Low | **Status**: Not Started

Enhanced functionality and quality-of-life improvements.

#### Tasks
- [ ] **Scratchpad System**
  - Implement floating overlay windows (`NSPanel` with `NSWindow.Level`)
  - Create toggle-able scratchpad workspaces
  - Add scratchpad window management and persistence
  - Build quick terminal/notes scratchpad

- [ ] **Multi-Monitor Support**
  - Per-monitor layout state and configuration
  - Cross-monitor window movement and swapping
  - Monitor-aware focus navigation
  - Display configuration change handling

- [ ] **Application Control**
  - App launcher integration with `NSWorkspace.openApplication`
  - Application switching and activation helpers
  - Workspace/application assignment automation
  - App lifecycle event handling

#### APIs & References  
- `NSPanel` ([Apple Developer](https://developer.apple.com/documentation/appkit/nspanel))
- `NSWorkspace.openApplication` ([Apple Developer](https://developer.apple.com/documentation/appkit/nsworkspace/openapplication%28at%3Aconfiguration%3Acompletionhandler%3A%29))
- `NSScreen.screens` ([Apple Developer](https://developer.apple.com/documentation/AppKit/NSScreen))

---

### 🧪 Block 8: Testing & Polish  
**Priority**: Medium | **Status**: Basic Test Structure

Testing infrastructure and stability improvements.

#### Tasks
- [ ] **Unit Testing**
  - Test coverage for layout algorithms
  - Window state management testing  
  - Rule engine validation testing
  - Mock accessibility system for testing

- [ ] **Integration Testing**  
  - End-to-end workflow testing
  - Permission handling testing
  - Multi-app interaction testing
  - Performance and memory usage testing

- [ ] **Stability & Error Handling**
  - AX operation timeout and retry logic
  - Graceful degradation for permission denials
  - Error recovery for system state changes
  - Crash prevention and recovery

#### Testing Framework
- Swift Testing framework (new in iOS 18/Xcode 16)
- Use `@Test` attribute and `#expect(...)` assertions
- UI tests continue using XCTest framework

---

## Implementation Phases

### Phase 1: Foundation (Blocks 1, 2, 6 - Menu Bar)
**Duration**: 2-3 weeks | **Goal**: Menu bar app with window detection and hotkeys

- ✅ Working window enumeration and tracking 
- Menu bar application architecture (no dock icon)
- Global hotkey system with basic actions
- Accessibility permissions and integration
- Simple window positioning capability

**Acceptance Criteria**:
- ✅ Can discover all windows system-wide with metadata
- Runs as background menu bar app with no visible windows
- Can move/resize windows via hotkeys with <25ms latency  
- Proper permission handling and user guidance

### Phase 2: Core Functionality (Blocks 3, 4)
**Duration**: 3-4 weeks | **Goal**: Full tiling window management

- Master-Stack and BSP layout engines
- Directional focus and window swapping
- Layout switching and persistence
- Multi-monitor basic support

**Acceptance Criteria**:
- Functional tiling layouts that reflow on window add/remove
- Reliable directional navigation and swapping
- Respect for `NSScreen.visibleFrame` boundaries

### Phase 3: Configuration & Polish (Blocks 5, 6)
**Duration**: 2-3 weeks | **Goal**: User-configurable, production-ready

- Rules engine for window behavior
- Complete settings interface
- Menu bar integration
- Documentation and user guides

**Acceptance Criteria**:
- Declarative rule configuration working
- Professional settings UI
- No dependency on private APIs

### Phase 4: Advanced Features (Blocks 7, 8)
**Duration**: 2-3 weeks | **Goal**: Feature-complete with quality assurance

- Scratchpad system
- Advanced multi-monitor support
- Comprehensive testing
- Performance optimization

**Acceptance Criteria**:
- Advanced features stable and documented
- Full test coverage for critical paths
- Production-ready stability and error handling

---

## Current Development Commands

### Building & Testing
```bash
# Build for macOS
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=macOS' build

# Run unit tests
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=macOS' -only-testing:HypermacTests test

# Code analysis
xcodebuild -project Hypermac.xcodeproj -scheme Hypermac -destination 'platform=macOS' analyze
```

---

## Technical Constraints & Considerations

### Application Architecture
🎯 **Menu Bar Application**: Hypermac runs as a background service with menu bar icon only
- No dock icon (`LSUIElement = true` in Info.plist)
- No persistent windows (except optional settings)  
- All interactions through menu bar dropdown
- Starts automatically on login (optional)

### What's Possible
✅ Window discovery and manipulation via official APIs  
✅ Global hotkeys through event taps  
✅ Multi-monitor awareness  
✅ Application launching and control  
✅ Always-on-top overlays and panels  
✅ Background menu bar operation

### What's Not Possible  
❌ **Mission Control Spaces management** - No public API available  
❌ **Private API usage** - Project uses only official Apple frameworks  
❌ **Window content access** - Limited by privacy restrictions  

### Privacy & Permissions Required
- **Accessibility**: Required for window manipulation
- **Screen Recording**: Optional, for enhanced window title access  
- **Input Monitoring**: For global hotkey capture

---

## Success Metrics

### Functional Goals
- [ ] 100% compatibility with Apple Silicon and Intel Macs
- [ ] <25ms window operation latency
- [ ] Support for 10+ concurrent applications
- [ ] Stable operation across system sleep/wake cycles
- [ ] Graceful handling of permission denials

### User Experience Goals
- [ ] One-click setup for common configurations
- [ ] Intuitive keybinding defaults (Hyprland-inspired)
- [ ] Visual feedback for all window operations
- [ ] Comprehensive documentation and tutorials
- [ ] Active community and plugin ecosystem

---

## Resources & Documentation

### Primary References
- [Apple Developer Documentation](https://developer.apple.com/documentation/)
- [Hyprland Wiki](https://wiki.hypr.land/) - For behavior patterns to replicate
- [PROJECT.md](./PROJECT.md) - Detailed technical implementation guide
- [HYPRLAND_LOGIC_ANALYSIS.md](./HYPRLAND_LOGIC_ANALYSIS.md) - Target behavior analysis

### Development Tools
- Xcode 16+ (Swift Testing framework)
- Accessibility Inspector (system debugging)
- Console.app (permission and error monitoring)
- `hyprctl` reference (for behavior comparison)

---

*Last Updated: August 30, 2025*  
*Next Review: Start of each new phase*