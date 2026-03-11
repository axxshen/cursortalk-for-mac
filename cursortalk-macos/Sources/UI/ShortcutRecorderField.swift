import AppKit
import Foundation

final class ShortcutRecorderField: NSTextField {
  var onChange: ((HotkeyDefinition) -> Void)?
  var onRecordingStateChange: ((Bool) -> Void)?

  private(set) var recordedHotkey: HotkeyDefinition
  private var isRecordingShortcut = false
  private var isArmed = false

  init(frame frameRect: NSRect, hotkey: HotkeyDefinition) {
    self.recordedHotkey = hotkey
    super.init(frame: frameRect)
    commonInit()
  }

  required init?(coder: NSCoder) {
    self.recordedHotkey = .current()
    super.init(coder: coder)
    commonInit()
  }

  private func commonInit() {
    isEditable = false
    isSelectable = false
    isBezeled = false
    isBordered = false
    drawsBackground = true
    font = .systemFont(ofSize: 15)
    alignment = .center
    focusRingType = .none
    placeholderString = "Click to record shortcut"
    wantsLayer = true
    layer?.cornerRadius = 10
    layer?.borderWidth = 1
    stringValue = recordedHotkey.display
    updateAppearance()
  }

  override var acceptsFirstResponder: Bool {
    true
  }

  override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
    true
  }

  override func mouseDown(with event: NSEvent) {
    window?.makeKeyAndOrderFront(nil)
    if isRecordingShortcut {
      cancelRecording()
      window?.makeFirstResponder(nil)
      return
    }
    isArmed = true
    window?.makeFirstResponder(self)
  }

  override func becomeFirstResponder() -> Bool {
    guard isArmed else { return false }
    isArmed = false
    beginRecording()
    return true
  }

  override func resignFirstResponder() -> Bool {
    isArmed = false
    endRecording()
    return true
  }

  override func keyDown(with event: NSEvent) {
    guard isRecordingShortcut, let hotkey = HotkeyDefinition.from(event: event) else {
      return
    }
    recordedHotkey = hotkey
    stringValue = hotkey.display
    onChange?(hotkey)
    window?.makeFirstResponder(nil)
  }

  func setRecordedHotkey(_ hotkey: HotkeyDefinition) {
    recordedHotkey = hotkey
    isArmed = false
    isRecordingShortcut = false
    stringValue = hotkey.display
    updateAppearance()
  }

  func cancelRecording() {
    endRecording()
  }

  private func beginRecording() {
    guard !isRecordingShortcut else { return }
    isRecordingShortcut = true
    stringValue = "Recording... press shortcut"
    updateAppearance()
    onRecordingStateChange?(true)
  }

  private func endRecording() {
    guard isRecordingShortcut else { return }
    isRecordingShortcut = false
    stringValue = recordedHotkey.display
    updateAppearance()
    onRecordingStateChange?(false)
  }

  private func updateAppearance() {
    if isRecordingShortcut {
      backgroundColor = .selectedControlColor
      textColor = .alternateSelectedControlTextColor
      layer?.borderColor = NSColor.keyboardFocusIndicatorColor.cgColor
      layer?.borderWidth = 2
    } else {
      backgroundColor = .textBackgroundColor
      textColor = .labelColor
      layer?.borderColor = NSColor.separatorColor.cgColor
      layer?.borderWidth = 1
    }
  }
}
