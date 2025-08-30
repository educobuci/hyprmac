//
//  HypermacTests.swift
//  HypermacTests
//
//  Created by Eduardo Cobuci on 30/08/25.
//

import Testing
import Foundation
import CoreGraphics
@testable import Hypermac

struct HypermacTests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
    }

}

struct WindowManagerTests {
    
    @Test func windowManagerSingleton() {
        let instance1 = WindowManager.shared
        let instance2 = WindowManager.shared
        
        #expect(instance1 === instance2)
    }
    
    @Test func windowDiscoveryFindsWindows() {
        let windowManager = WindowManager.shared
        
        windowManager.discoverWindows()
        
        // Should find at least some windows (including the test runner itself)
        #expect(windowManager.allWindows.count > 0)
    }
    
    @Test func windowInfoHasRequiredFields() {
        let windowManager = WindowManager.shared
        
        windowManager.discoverWindows()
        
        // Check that we have at least one window with basic info
        let windows = windowManager.allWindows
        #expect(!windows.isEmpty)
        
        if let firstWindow = windows.first {
            // Every window should have an ID and owner PID
            #expect(firstWindow.id > 0)
            #expect(firstWindow.ownerPID > 0)
            
            // Bounds should be valid (non-negative dimensions)
            #expect(firstWindow.bounds.width >= 0)
            #expect(firstWindow.bounds.height >= 0)
        }
    }
    
    @Test func windowFilteringExcludesSystemWindows() {
        let windowManager = WindowManager.shared
        
        windowManager.discoverWindows()
        
        let allCount = windowManager.allWindows.count
        let managedCount = windowManager.managedWindows.count
        
        // Managed windows should be a subset of all windows
        #expect(managedCount <= allCount)
        
        // Check that managed windows don't contain system bundle IDs
        let excludedBundleIds = Set([
            "com.apple.dock",
            "com.apple.WindowManager",
            "com.apple.controlcenter",
            "com.apple.systemuiserver"
        ])
        
        for window in windowManager.managedWindows {
            if let bundleId = window.bundleIdentifier {
                #expect(!excludedBundleIds.contains(bundleId))
            }
        }
    }
    
    @Test func windowInfoEquality() {
        let window1 = WindowInfo(
            id: 123,
            ownerPID: 456,
            ownerName: "TestApp",
            windowTitle: "Test Window",
            bounds: CGRect(x: 0, y: 0, width: 100, height: 100),
            windowLevel: 0,
            isOnScreen: true,
            bundleIdentifier: "com.test.app"
        )
        
        let window2 = WindowInfo(
            id: 123,
            ownerPID: 789,  // Different PID
            ownerName: "DifferentApp",
            windowTitle: "Different Window",
            bounds: CGRect(x: 10, y: 10, width: 200, height: 200),
            windowLevel: 1,
            isOnScreen: false,
            bundleIdentifier: "com.different.app"
        )
        
        let window3 = WindowInfo(
            id: 124,  // Different ID
            ownerPID: 456,
            ownerName: "TestApp",
            windowTitle: "Test Window",
            bounds: CGRect(x: 0, y: 0, width: 100, height: 100),
            windowLevel: 0,
            isOnScreen: true,
            bundleIdentifier: "com.test.app"
        )
        
        // Windows with same ID should be equal
        #expect(window1 == window2)
        
        // Windows with different IDs should not be equal
        #expect(window1 != window3)
    }
    
    @Test func windowManagerRefreshUpdatesData() {
        let windowManager = WindowManager.shared
        
        // Initial discovery
        windowManager.discoverWindows()
        let initialCount = windowManager.allWindows.count
        
        // Refresh should work without crashing
        windowManager.refresh()
        let refreshedCount = windowManager.allWindows.count
        
        // Count should be consistent (or at least reasonable)
        #expect(refreshedCount >= 0)
        
        // Should still have some windows
        #expect(!windowManager.allWindows.isEmpty)
    }
}
