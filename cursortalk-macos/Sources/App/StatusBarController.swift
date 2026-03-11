import AppKit
import Foundation

final class StatusBarController: NSObject {
  private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
  private let menu = NSMenu()
  private let stateItem = NSMenuItem(title: "Status: Ready", action: nil, keyEquivalent: "")
  private let toggleItem = NSMenuItem(title: "Toggle Recording", action: #selector(toggleRecording), keyEquivalent: "")
  private let openItem = NSMenuItem(title: "Settings…", action: #selector(openWindow), keyEquivalent: "")
  private let accessibilityItem = NSMenuItem(title: "Accessibility Setup", action: #selector(requestAccessibility), keyEquivalent: "")
  private let microphoneItem = NSMenuItem(title: "Microphone Setup", action: #selector(requestMicrophone), keyEquivalent: "")
  private let quitItem = NSMenuItem(title: "Quit CursorTalk", action: #selector(quitApp), keyEquivalent: "q")

  var onToggleRecording: (() -> Void)?
  var onOpenWindow: (() -> Void)?
  var onRequestAccessibility: (() -> Void)?
  var onRequestMicrophone: (() -> Void)?

  override init() {
    super.init()

    stateItem.isEnabled = false
    toggleItem.target = self
    openItem.target = self
    accessibilityItem.target = self
    microphoneItem.target = self
    quitItem.target = self

    menu.addItem(stateItem)
    menu.addItem(.separator())
    menu.addItem(toggleItem)
    menu.addItem(openItem)
    menu.addItem(.separator())
    menu.addItem(accessibilityItem)
    menu.addItem(microphoneItem)
    menu.addItem(.separator())
    menu.addItem(quitItem)

    statusItem.menu = menu
    configureStatusItemAppearance()
  }

  func update(state: String, isRecording: Bool) {
    stateItem.title = "Status: \(state)"
    toggleItem.title = isRecording ? "Stop Recording" : "Toggle Recording"
    statusItem.button?.toolTip = isRecording ? "CursorTalk is recording" : "CursorTalk"
  }

  private func configureStatusItemAppearance() {
    guard let button = statusItem.button else { return }
    button.title = ""
    button.toolTip = "CursorTalk"
    if let iconURL = Bundle.main.url(forResource: "MenuBarIcon", withExtension: "png"),
       let image = NSImage(contentsOf: iconURL)
    {
      image.size = NSSize(width: 18, height: 18)
      button.image = image
      button.imagePosition = .imageOnly
    } else {
      button.title = "CT"
    }
  }

  @objc private func toggleRecording() {
    onToggleRecording?()
  }

  @objc private func openWindow() {
    onOpenWindow?()
  }

  @objc private func requestAccessibility() {
    onRequestAccessibility?()
  }

  @objc private func requestMicrophone() {
    onRequestMicrophone?()
  }

  @objc private func quitApp() {
    NSApp.terminate(nil)
  }
}
