import AppKit
import Carbon.HIToolbox
import CoreGraphics
import Foundation

final class TextInserter {
  func insert(_ text: String) throws {
    guard hasAccessibilityPermission() else {
      throw NSError(
        domain: "CursorTalkNativePoc",
        code: 20,
        userInfo: [NSLocalizedDescriptionKey: "Accessibility permission is required to paste text into other apps."]
      )
    }

    let pasteboard = NSPasteboard.general
    pasteboard.clearContents()
    pasteboard.setString(text, forType: .string)

    guard let source = CGEventSource(stateID: .hidSystemState) else {
      throw NSError(
        domain: "CursorTalkNativePoc",
        code: 21,
        userInfo: [NSLocalizedDescriptionKey: "Failed to create event source."]
      )
    }

    let keyCode = CGKeyCode(kVK_ANSI_V)
    let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true)
    let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)

    keyDown?.flags = CGEventFlags.maskCommand
    keyUp?.flags = CGEventFlags.maskCommand
    keyDown?.post(tap: CGEventTapLocation.cghidEventTap)
    keyUp?.post(tap: CGEventTapLocation.cghidEventTap)
  }
}
