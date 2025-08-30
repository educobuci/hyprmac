//
//  GlobalKeybindingManager.swift
//  Hyprapple
//
//  Created by Eduardo Cobuci on 30/08/25.
//

import Foundation
import AppKit
import Carbon.HIToolbox

class GlobalKeybindingManager: ObservableObject {
    private var hotKeys: [UInt32: EventHotKeyRef?] = [:]
    private var hotKeyCounter: UInt32 = 1
    
    static let shared = GlobalKeybindingManager()
    
    private init() {}
    
    func registerHotKey(keyCode: UInt32, modifiers: UInt32, action: @escaping () -> Void) -> UInt32? {
        let hotKeyID = EventHotKeyID(signature: fourCharCode("HYPR"), id: hotKeyCounter)
        var hotKeyRef: EventHotKeyRef?
        
        let status = RegisterEventHotKey(keyCode, modifiers, hotKeyID, GetApplicationEventTarget(), 0, &hotKeyRef)
        
        if status == noErr {
            hotKeys[hotKeyCounter] = hotKeyRef
            HotKeyActions.shared.setAction(for: hotKeyCounter, action: action)
            hotKeyCounter += 1
            return hotKeyCounter - 1
        }
        
        return nil
    }
    
    func unregisterHotKey(_ id: UInt32) {
        if let hotKeyRef = hotKeys[id] {
            UnregisterEventHotKey(hotKeyRef)
            hotKeys.removeValue(forKey: id)
            HotKeyActions.shared.removeAction(for: id)
        }
    }
    
    func startListening() {
        let eventSpec = [
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        ]
        
        var eventHandlerRef: EventHandlerRef?
        let status = InstallEventHandler(
            GetApplicationEventTarget(),
            { (nextHandler, event, userData) -> OSStatus in
                var hotKeyID = EventHotKeyID()
                let status = GetEventParameter(
                    event,
                    UInt32(kEventParamDirectObject),
                    UInt32(typeEventHotKeyID),
                    nil,
                    MemoryLayout<EventHotKeyID>.size,
                    nil,
                    &hotKeyID
                )
                
                if status == noErr {
                    HotKeyActions.shared.executeAction(for: hotKeyID.id)
                }
                
                return noErr
            },
            1,
            eventSpec,
            nil,
            &eventHandlerRef
        )
        
        if status != noErr {
            print("Failed to install event handler: \(status)")
        }
    }
}

class HotKeyActions {
    static let shared = HotKeyActions()
    private var actions: [UInt32: () -> Void] = [:]
    
    private init() {}
    
    func setAction(for id: UInt32, action: @escaping () -> Void) {
        actions[id] = action
    }
    
    func removeAction(for id: UInt32) {
        actions.removeValue(forKey: id)
    }
    
    func executeAction(for id: UInt32) {
        DispatchQueue.main.async {
            self.actions[id]?()
        }
    }
}

private func fourCharCode(_ string: String) -> UInt32 {
    let chars = Array(string.utf8)
    guard chars.count == 4 else { return 0 }
    return UInt32(chars[0]) << 24 | UInt32(chars[1]) << 16 | UInt32(chars[2]) << 8 | UInt32(chars[3])
}