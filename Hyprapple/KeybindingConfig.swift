//
//  KeybindingConfig.swift
//  Hyprapple
//
//  Created by Eduardo Cobuci on 30/08/25.
//

import Foundation
import AppKit
import Carbon.HIToolbox

class KeybindingConfig {
    static func setupDefaultKeybindings() {
        let manager = GlobalKeybindingManager.shared
        
        let cmdEnterKeyCode: UInt32 = 36
        let cmdModifier: UInt32 = UInt32(cmdKey)
        
        _ = manager.registerHotKey(
            keyCode: cmdEnterKeyCode,
            modifiers: cmdModifier,
            action: {
                KeybindingActions.openITerm2()
            }
        )
    }
}

class KeybindingActions {
    static func openITerm2() {
        let task = Process()
        task.launchPath = "/usr/bin/open"
        task.arguments = ["-a", "iTerm"]
        
        do {
            try task.run()
        } catch {
            print("Failed to open iTerm2: \(error)")
            
            fallbackOpenTerminal()
        }
    }
    
    private static func fallbackOpenTerminal() {
        let task = Process()
        task.launchPath = "/usr/bin/open"
        task.arguments = ["-a", "Terminal"]
        
        do {
            try task.run()
        } catch {
            print("Failed to open Terminal as fallback: \(error)")
        }
    }
}