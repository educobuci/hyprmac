//
//  MenuBarManager.swift
//  Hypermac
//
//  Created by Eduardo Cobuci on 30/08/25.
//

import AppKit
import SwiftUI

class MenuBarManager: NSObject, ObservableObject {
    private var statusItem: NSStatusItem?
    private var settingsWindow: NSWindow?
    
    static let shared = MenuBarManager()
    
    private override init() {
        super.init()
    }
    
    func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let statusButton = statusItem?.button {
            // Use SF Symbol for now, can be replaced with custom icon later
            statusButton.image = NSImage(systemSymbolName: "rectangle.3.group", accessibilityDescription: "Hypermac")
            statusButton.toolTip = "Hypermac - Window Manager"
        }
        
        createMenu()
    }
    
    private func createMenu() {
        let menu = NSMenu()
        
        // Status section
        let statusMenuItem = NSMenuItem(title: "Hypermac Window Manager", action: nil, keyEquivalent: "")
        statusMenuItem.isEnabled = false
        menu.addItem(statusMenuItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Window info
        let windowManager = WindowManager.shared
        windowManager.refresh()
        
        let windowCountItem = NSMenuItem(title: "Windows: \(windowManager.managedWindows.count) managed / \(windowManager.allWindows.count) total", action: nil, keyEquivalent: "")
        windowCountItem.isEnabled = false
        menu.addItem(windowCountItem)
        
        menu.addItem(NSMenuItem.separator())
        
        // Main actions
        menu.addItem(NSMenuItem(title: "Show Settings", action: #selector(showSettings), keyEquivalent: ","))
        menu.addItem(NSMenuItem(title: "Refresh Windows", action: #selector(refreshWindows), keyEquivalent: "r"))
        
        menu.addItem(NSMenuItem.separator())
        
        // Quit
        menu.addItem(NSMenuItem(title: "Quit Hypermac", action: #selector(quit), keyEquivalent: "q"))
        
        self.statusItem?.menu = menu
        
        // Set target for menu items
        for item in menu.items {
            item.target = self
        }
    }
    
    @objc private func showSettings() {
        print("Opening settings window...")
    }
    
    @objc private func refreshWindows() {
        WindowManager.shared.refresh()
        updateMenu()
    }
    
    @objc private func quit() {
        NSApplication.shared.terminate(nil)
    }
    
    func updateMenu() {
        createMenu()
    }
}