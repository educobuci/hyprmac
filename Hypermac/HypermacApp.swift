//
//  HypermacApp.swift
//  Hypermac
//
//  Created by Eduardo Cobuci on 30/08/25.
//

import SwiftUI

@main
struct HypermacApp: App {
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
