import AppKit
import Foundation

final class NativePocAppDelegate: NSObject, NSApplicationDelegate {
  private var window: NSWindow?
  private var viewController: NativePocViewController?
  private let statusBarController = StatusBarController()

  func applicationDidFinishLaunching(_ notification: Notification) {
    if CommandLine.arguments.contains("--smoke-test") {
      runSmokeTest()
      return
    }

    NSApp.setActivationPolicy(.regular)
    configureApplicationIcon()
    let viewController = NativePocViewController()
    viewController.onStateChanged = { [weak self] state, isRecording in
      self?.statusBarController.update(state: state, isRecording: isRecording)
    }
    let window = NSWindow(
      contentRect: NSRect(x: 0, y: 0, width: 920, height: 700),
      styleMask: [.titled, .closable, .miniaturizable, .resizable],
      backing: .buffered,
      defer: false
    )
    window.title = "CursorTalk"
    window.isReleasedWhenClosed = false
    window.minSize = NSSize(width: 780, height: 620)
    window.center()
    window.contentViewController = viewController
    window.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
    self.window = window
    self.viewController = viewController

    statusBarController.onOpenWindow = { [weak self] in
      self?.openMainWindow()
    }
    statusBarController.onToggleRecording = { [weak self] in
      self?.viewController?.toggleRecordingFromOutside()
    }
    statusBarController.onRequestAccessibility = {
      promptForAccessibilityIfNeeded()
    }
    statusBarController.onRequestMicrophone = {
      requestMicrophonePermission { _ in }
    }
    statusBarController.update(state: "Ready", isRecording: false)
    buildMainMenu()
  }

  func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
    false
  }

  private func configureApplicationIcon() {
    if let iconURL = Bundle.main.url(forResource: "AppIcon", withExtension: "png"),
       let image = NSImage(contentsOf: iconURL)
    {
      NSApp.applicationIconImage = image
    }
  }

  private func runSmokeTest() {
    let engine = NativePocEngine()
    guard let sampleURL = Bundle.main.url(forResource: "sample", withExtension: "aiff") else {
      fputs("Missing bundled sample.aiff\n", stderr)
      NSApp.terminate(nil)
      return
    }

    let result = try! engine.transcribe(url: sampleURL)
    print(result.text)
    NSApp.terminate(nil)
  }

  private func openMainWindow() {
    window?.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  private func buildMainMenu() {
    let mainMenu = NSMenu()
    let appItem = NSMenuItem()
    mainMenu.addItem(appItem)

    let appMenu = NSMenu()
    appMenu.addItem(withTitle: "About CursorTalk", action: #selector(showAboutPanel), keyEquivalent: "").target = self
    appMenu.addItem(.separator())
    appMenu.addItem(withTitle: "Open CursorTalk", action: #selector(openMainWindowMenu), keyEquivalent: ",").target = self
    appMenu.addItem(.separator())
    appMenu.addItem(withTitle: "Quit CursorTalk", action: #selector(quitApp), keyEquivalent: "q").target = self
    appItem.submenu = appMenu

    NSApp.mainMenu = mainMenu
  }

  @objc private func openMainWindowMenu() {
    openMainWindow()
  }

  @objc private func showAboutPanel() {
    let shortVersion =
      Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.0"
    let build =
      Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    let alert = NSAlert()
    alert.messageText = "About CursorTalk"
    alert.informativeText = """
    Version \(shortVersion) (\(build))

    CursorTalk is dual-licensed under AGPL-3.0-or-later for open-source use.
    Separate commercial licenses are available for proprietary use.

    Source: https://github.com/axxshen/cursortalk
    Commercial licensing: support@cursortalk.app
    """
    alert.addButton(withTitle: "OK")
    alert.runModal()
  }

  @objc private func quitApp() {
    NSApp.terminate(nil)
  }
}
