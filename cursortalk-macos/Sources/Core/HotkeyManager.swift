import Carbon.HIToolbox
import Foundation

final class HotkeyManager {
  private var eventHandler: EventHandlerRef?
  private var hotKeyRef: EventHotKeyRef?
  private let onTrigger: () -> Void
  private let signature = fourCharCode("CTNP")
  private var hotkey: HotkeyDefinition
  private var lastTriggerAt = Date.distantPast
  private let debounceWindow: TimeInterval = 0.3

  init(hotkey: HotkeyDefinition, onTrigger: @escaping () -> Void) {
    self.hotkey = hotkey
    self.onTrigger = onTrigger
  }

  func register() throws {
    try installHandlerIfNeeded()
    try registerHotkey()
  }

  func update(hotkey: HotkeyDefinition) throws {
    unregisterHotkey()
    self.hotkey = hotkey
    try registerHotkey()
  }

  private func installHandlerIfNeeded() throws {
    guard eventHandler == nil else { return }

    let eventSpec = EventTypeSpec(
      eventClass: OSType(kEventClassKeyboard),
      eventKind: UInt32(kEventHotKeyPressed)
    )

    let callback: EventHandlerUPP = { _, _, userData in
      guard let userData else { return noErr }
      let manager = Unmanaged<HotkeyManager>.fromOpaque(userData).takeUnretainedValue()
      manager.fire()
      return noErr
    }

    let installStatus = InstallEventHandler(
      GetApplicationEventTarget(),
      callback,
      1,
      [eventSpec],
      Unmanaged.passUnretained(self).toOpaque(),
      &eventHandler
    )

    guard installStatus == noErr else {
      throw NSError(
        domain: "CursorTalkNative",
        code: Int(installStatus),
        userInfo: [NSLocalizedDescriptionKey: "Failed to install global hotkey handler (\(installStatus))."]
      )
    }
  }

  private func registerHotkey() throws {
    let hotKeyID = EventHotKeyID(signature: signature, id: 1)
    let registerStatus = RegisterEventHotKey(
      hotkey.keyCode,
      hotkey.carbonModifiers,
      hotKeyID,
      GetApplicationEventTarget(),
      0,
      &hotKeyRef
    )

    guard registerStatus == noErr else {
      throw NSError(
        domain: "CursorTalkNative",
        code: Int(registerStatus),
        userInfo: [NSLocalizedDescriptionKey: "Failed to register \(hotkey.display) (\(registerStatus))."]
      )
    }
  }

  private func unregisterHotkey() {
    if let hotKeyRef {
      UnregisterEventHotKey(hotKeyRef)
      self.hotKeyRef = nil
    }
  }

  private func fire() {
    let now = Date()
    guard now.timeIntervalSince(lastTriggerAt) >= debounceWindow else { return }
    lastTriggerAt = now
    onTrigger()
  }

  deinit {
    unregisterHotkey()
    if let eventHandler {
      RemoveEventHandler(eventHandler)
    }
  }
}
