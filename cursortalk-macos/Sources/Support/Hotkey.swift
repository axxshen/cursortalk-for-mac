import AppKit
import Carbon.HIToolbox
import Foundation

struct HotkeyDefinition: Equatable {
  let canonical: String
  let display: String
  let keyCode: UInt32
  let carbonModifiers: UInt32

  static let defaultsKey = "CursorTalkHotkey"
  static let defaultHotkey = HotkeyDefinition(
    canonical: "ctrl+alt+l",
    display: "Control + Option + L",
    keyCode: UInt32(kVK_ANSI_L),
    carbonModifiers: UInt32(controlKey | optionKey)
  )

  static func current() -> HotkeyDefinition {
    guard let stored = UserDefaults.standard.string(forKey: defaultsKey),
          let hotkey = fromCanonical(stored) else {
      return defaultHotkey
    }
    return hotkey
  }

  func persist() {
    UserDefaults.standard.set(canonical, forKey: Self.defaultsKey)
  }

  static func fromCanonical(_ canonical: String) -> HotkeyDefinition? {
    let tokens = canonical
      .split(separator: "+")
      .map { normalizeToken(String($0)) }
      .filter { !$0.isEmpty }

    guard !tokens.isEmpty else { return nil }
    let modifiers = tokens.filter { modifierDisplayMap[$0] != nil }
    let keys = tokens.filter { modifierDisplayMap[$0] == nil }
    guard keys.count == 1, let keySpec = keyMap[keys[0]] else { return nil }

    var normalizedTokens: [String] = []
    var displayTokens: [String] = []
    var carbonModifiers: UInt32 = 0

    for modifier in ["ctrl", "alt", "shift", "cmd"] where modifiers.contains(modifier) {
      normalizedTokens.append(modifier)
      displayTokens.append(modifierDisplayMap[modifier]!)
      carbonModifiers |= modifierMaskMap[modifier] ?? 0
    }

    normalizedTokens.append(keySpec.canonical)
    displayTokens.append(keySpec.display)

    return HotkeyDefinition(
      canonical: normalizedTokens.joined(separator: "+"),
      display: displayTokens.joined(separator: " + "),
      keyCode: keySpec.keyCode,
      carbonModifiers: carbonModifiers
    )
  }

  static func from(event: NSEvent) -> HotkeyDefinition? {
    guard let keySpec = keySpec(for: UInt32(event.keyCode)) else {
      return nil
    }

    var normalizedTokens: [String] = []
    var displayTokens: [String] = []
    var carbonModifiers: UInt32 = 0
    let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

    if flags.contains(.control) {
      normalizedTokens.append("ctrl")
      displayTokens.append("Control")
      carbonModifiers |= UInt32(controlKey)
    }
    if flags.contains(.option) {
      normalizedTokens.append("alt")
      displayTokens.append("Option")
      carbonModifiers |= UInt32(optionKey)
    }
    if flags.contains(.shift) {
      normalizedTokens.append("shift")
      displayTokens.append("Shift")
      carbonModifiers |= UInt32(shiftKey)
    }
    if flags.contains(.command) {
      normalizedTokens.append("cmd")
      displayTokens.append("Command")
      carbonModifiers |= UInt32(cmdKey)
    }

    normalizedTokens.append(keySpec.canonical)
    displayTokens.append(keySpec.display)

    return HotkeyDefinition(
      canonical: normalizedTokens.joined(separator: "+"),
      display: displayTokens.joined(separator: " + "),
      keyCode: keySpec.keyCode,
      carbonModifiers: carbonModifiers
    )
  }

  private static func normalizeToken(_ token: String) -> String {
    let lower = token
      .trimmingCharacters(in: .whitespacesAndNewlines)
      .lowercased()
      .replacingOccurrences(of: "command", with: "cmd")
      .replacingOccurrences(of: "control", with: "ctrl")
      .replacingOccurrences(of: "option", with: "alt")
    return lower
  }

  private static func keySpec(for keyCode: UInt32) -> KeySpec? {
    keyMap.values.first(where: { $0.keyCode == keyCode })
  }

  private struct KeySpec {
    let canonical: String
    let display: String
    let keyCode: UInt32
  }

  private static let modifierDisplayMap: [String: String] = [
    "ctrl": "Control",
    "alt": "Option",
    "shift": "Shift",
    "cmd": "Command",
  ]

  private static let modifierMaskMap: [String: UInt32] = [
    "ctrl": UInt32(controlKey),
    "alt": UInt32(optionKey),
    "shift": UInt32(shiftKey),
    "cmd": UInt32(cmdKey),
  ]

  private static let keyMap: [String: KeySpec] = [
    "a": .init(canonical: "a", display: "A", keyCode: UInt32(kVK_ANSI_A)),
    "b": .init(canonical: "b", display: "B", keyCode: UInt32(kVK_ANSI_B)),
    "c": .init(canonical: "c", display: "C", keyCode: UInt32(kVK_ANSI_C)),
    "d": .init(canonical: "d", display: "D", keyCode: UInt32(kVK_ANSI_D)),
    "e": .init(canonical: "e", display: "E", keyCode: UInt32(kVK_ANSI_E)),
    "f": .init(canonical: "f", display: "F", keyCode: UInt32(kVK_ANSI_F)),
    "g": .init(canonical: "g", display: "G", keyCode: UInt32(kVK_ANSI_G)),
    "h": .init(canonical: "h", display: "H", keyCode: UInt32(kVK_ANSI_H)),
    "i": .init(canonical: "i", display: "I", keyCode: UInt32(kVK_ANSI_I)),
    "j": .init(canonical: "j", display: "J", keyCode: UInt32(kVK_ANSI_J)),
    "k": .init(canonical: "k", display: "K", keyCode: UInt32(kVK_ANSI_K)),
    "l": .init(canonical: "l", display: "L", keyCode: UInt32(kVK_ANSI_L)),
    "m": .init(canonical: "m", display: "M", keyCode: UInt32(kVK_ANSI_M)),
    "n": .init(canonical: "n", display: "N", keyCode: UInt32(kVK_ANSI_N)),
    "o": .init(canonical: "o", display: "O", keyCode: UInt32(kVK_ANSI_O)),
    "p": .init(canonical: "p", display: "P", keyCode: UInt32(kVK_ANSI_P)),
    "q": .init(canonical: "q", display: "Q", keyCode: UInt32(kVK_ANSI_Q)),
    "r": .init(canonical: "r", display: "R", keyCode: UInt32(kVK_ANSI_R)),
    "s": .init(canonical: "s", display: "S", keyCode: UInt32(kVK_ANSI_S)),
    "t": .init(canonical: "t", display: "T", keyCode: UInt32(kVK_ANSI_T)),
    "u": .init(canonical: "u", display: "U", keyCode: UInt32(kVK_ANSI_U)),
    "v": .init(canonical: "v", display: "V", keyCode: UInt32(kVK_ANSI_V)),
    "w": .init(canonical: "w", display: "W", keyCode: UInt32(kVK_ANSI_W)),
    "x": .init(canonical: "x", display: "X", keyCode: UInt32(kVK_ANSI_X)),
    "y": .init(canonical: "y", display: "Y", keyCode: UInt32(kVK_ANSI_Y)),
    "z": .init(canonical: "z", display: "Z", keyCode: UInt32(kVK_ANSI_Z)),
    "0": .init(canonical: "0", display: "0", keyCode: UInt32(kVK_ANSI_0)),
    "1": .init(canonical: "1", display: "1", keyCode: UInt32(kVK_ANSI_1)),
    "2": .init(canonical: "2", display: "2", keyCode: UInt32(kVK_ANSI_2)),
    "3": .init(canonical: "3", display: "3", keyCode: UInt32(kVK_ANSI_3)),
    "4": .init(canonical: "4", display: "4", keyCode: UInt32(kVK_ANSI_4)),
    "5": .init(canonical: "5", display: "5", keyCode: UInt32(kVK_ANSI_5)),
    "6": .init(canonical: "6", display: "6", keyCode: UInt32(kVK_ANSI_6)),
    "7": .init(canonical: "7", display: "7", keyCode: UInt32(kVK_ANSI_7)),
    "8": .init(canonical: "8", display: "8", keyCode: UInt32(kVK_ANSI_8)),
    "9": .init(canonical: "9", display: "9", keyCode: UInt32(kVK_ANSI_9)),
    "space": .init(canonical: "space", display: "Space", keyCode: UInt32(kVK_Space)),
    "enter": .init(canonical: "enter", display: "Enter", keyCode: UInt32(kVK_Return)),
    "tab": .init(canonical: "tab", display: "Tab", keyCode: UInt32(kVK_Tab)),
    "esc": .init(canonical: "esc", display: "Escape", keyCode: UInt32(kVK_Escape)),
    "delete": .init(canonical: "delete", display: "Delete", keyCode: UInt32(kVK_Delete)),
    "f1": .init(canonical: "f1", display: "F1", keyCode: UInt32(kVK_F1)),
    "f2": .init(canonical: "f2", display: "F2", keyCode: UInt32(kVK_F2)),
    "f3": .init(canonical: "f3", display: "F3", keyCode: UInt32(kVK_F3)),
    "f4": .init(canonical: "f4", display: "F4", keyCode: UInt32(kVK_F4)),
    "f5": .init(canonical: "f5", display: "F5", keyCode: UInt32(kVK_F5)),
    "f6": .init(canonical: "f6", display: "F6", keyCode: UInt32(kVK_F6)),
    "f7": .init(canonical: "f7", display: "F7", keyCode: UInt32(kVK_F7)),
    "f8": .init(canonical: "f8", display: "F8", keyCode: UInt32(kVK_F8)),
    "f9": .init(canonical: "f9", display: "F9", keyCode: UInt32(kVK_F9)),
    "f10": .init(canonical: "f10", display: "F10", keyCode: UInt32(kVK_F10)),
    "f11": .init(canonical: "f11", display: "F11", keyCode: UInt32(kVK_F11)),
    "f12": .init(canonical: "f12", display: "F12", keyCode: UInt32(kVK_F12)),
  ]
}
