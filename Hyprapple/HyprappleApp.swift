//
//  HyprappleApp.swift
//  Hyprapple
//
//  Created by Eduardo Cobuci on 30/08/25.
//

import SwiftUI

@main
struct HyprappleApp: App {
    init() {
        setupGlobalKeybindings()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
    
    private func setupGlobalKeybindings() {
        let manager = GlobalKeybindingManager.shared
        manager.startListening()
        KeybindingConfig.setupDefaultKeybindings()
    }
}
