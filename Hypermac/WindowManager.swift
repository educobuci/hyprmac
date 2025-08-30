//
//  WindowManager.swift
//  Hypermac
//
//  Created by Eduardo Cobuci on 30/08/25.
//

import Foundation
import CoreGraphics
import AppKit

/// Metadata for a window discovered by the system
struct WindowInfo: Identifiable, Equatable {
    let id: CGWindowID
    let ownerPID: pid_t
    let ownerName: String?
    let windowTitle: String?
    let bounds: CGRect
    let windowLevel: CGWindowLevel
    let isOnScreen: Bool
    let bundleIdentifier: String?
    
    static func == (lhs: WindowInfo, rhs: WindowInfo) -> Bool {
        return lhs.id == rhs.id
    }
}

/// Manages system-wide window discovery and tracking
class WindowManager: ObservableObject {
    static let shared = WindowManager()
    
    @Published private(set) var allWindows: [WindowInfo] = []
    @Published private(set) var managedWindows: [WindowInfo] = []
    
    private let excludedBundleIdentifiers = Set([
        "com.apple.dock",
        "com.apple.WindowManager",
        "com.apple.controlcenter",
        "com.apple.systemuiserver",
        "com.apple.menuextra",
        "com.apple.notificationcenterui",
        "com.apple.spotlight",
        "com.apple.screensaver"
    ])
    
    private let minimumWindowSize: CGSize = CGSize(width: 50, height: 50)
    
    private init() {}
    
    /// Discovers all windows currently visible on the system
    func discoverWindows() {
        guard let windowList = CGWindowListCopyWindowInfo([.optionOnScreenOnly, .excludeDesktopElements], kCGNullWindowID) as? [[String: Any]] else {
            print("Failed to get window list")
            return
        }
        
        let discoveredWindows = windowList.compactMap { windowDict -> WindowInfo? in
            return self.parseWindowInfo(from: windowDict)
        }
        
        DispatchQueue.main.async {
            self.allWindows = discoveredWindows
            self.managedWindows = self.filterManagedWindows(from: discoveredWindows)
        }
    }
    
    /// Parses window information from CGWindowListCopyWindowInfo dictionary
    private func parseWindowInfo(from windowDict: [String: Any]) -> WindowInfo? {
        // Extract required fields
        guard let windowID = windowDict[kCGWindowNumber as String] as? CGWindowID,
              let ownerPID = windowDict[kCGWindowOwnerPID as String] as? pid_t else {
            return nil
        }
        
        // Extract window bounds
        guard let boundsDict = windowDict[kCGWindowBounds as String] as? [String: Any],
              let x = boundsDict["X"] as? CGFloat,
              let y = boundsDict["Y"] as? CGFloat,
              let width = boundsDict["Width"] as? CGFloat,
              let height = boundsDict["Height"] as? CGFloat else {
            return nil
        }
        let bounds = CGRect(x: x, y: y, width: width, height: height)
        
        // Extract optional fields
        let ownerName = windowDict[kCGWindowOwnerName as String] as? String
        let windowTitle = windowDict[kCGWindowName as String] as? String
        let windowLevel = windowDict[kCGWindowLayer as String] as? CGWindowLevel ?? 0
        let isOnScreen = windowDict[kCGWindowIsOnscreen as String] as? Bool ?? false
        
        // Get bundle identifier from PID
        let bundleIdentifier = getBundleIdentifier(for: ownerPID)
        
        return WindowInfo(
            id: windowID,
            ownerPID: ownerPID,
            ownerName: ownerName,
            windowTitle: windowTitle,
            bounds: bounds,
            windowLevel: windowLevel,
            isOnScreen: isOnScreen,
            bundleIdentifier: bundleIdentifier
        )
    }
    
    /// Filters windows to only include those we want to manage
    private func filterManagedWindows(from windows: [WindowInfo]) -> [WindowInfo] {
        return windows.filter { window in
            // Exclude system applications
            if let bundleID = window.bundleIdentifier,
               excludedBundleIdentifiers.contains(bundleID) {
                return false
            }
            
            // Exclude windows that are too small
            if window.bounds.width < minimumWindowSize.width ||
               window.bounds.height < minimumWindowSize.height {
                return false
            }
            
            // Exclude windows that are not on screen
            if !window.isOnScreen {
                return false
            }
            
            // Exclude windows at system levels (menu bar, dock, etc.)
            if window.windowLevel < CGWindowLevelForKey(.normalWindow) {
                return false
            }
            
            return true
        }
    }
    
    /// Gets the bundle identifier for a given process ID
    private func getBundleIdentifier(for pid: pid_t) -> String? {
        let runningApp = NSRunningApplication(processIdentifier: pid)
        return runningApp?.bundleIdentifier
    }
    
    /// Gets detailed information for a specific window
    func getWindowInfo(for windowID: CGWindowID) -> WindowInfo? {
        return allWindows.first { $0.id == windowID }
    }
    
    /// Gets all windows owned by a specific application
    func getWindows(for bundleIdentifier: String) -> [WindowInfo] {
        return managedWindows.filter { $0.bundleIdentifier == bundleIdentifier }
    }
    
    /// Gets all windows owned by a specific process
    func getWindows(for pid: pid_t) -> [WindowInfo] {
        return managedWindows.filter { $0.ownerPID == pid }
    }
    
    /// Refreshes window information
    func refresh() {
        discoverWindows()
    }
}

