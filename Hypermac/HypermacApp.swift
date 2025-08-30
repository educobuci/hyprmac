//
//  HypermacApp.swift
//  Hypermac
//
//  Created by Eduardo Cobuci on 30/08/25.
//

import SwiftUI
import AppKit

@main
struct HypermacApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    
    var body: some Scene {
        Settings {
            // Empty settings - we handle settings through menu bar
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate, ObservableObject {
    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide the app from dock and menu bar (except our status item)
        NSApp.setActivationPolicy(.accessory)
        
        // Setup menu bar
        MenuBarManager.shared.setupMenuBar()
        
        // Setup global keybindings
        setupGlobalKeybindings()
        
        // Initial window discovery
        WindowManager.shared.refresh()
    }
    
    private func setupGlobalKeybindings() {
        let manager = GlobalKeybindingManager.shared
        manager.startListening()
        KeybindingConfig.setupDefaultKeybindings()
    }
    
    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Don't quit when settings window is closed - keep running in menu bar
        return false
    }
}
