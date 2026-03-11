import AppKit
import SwiftUI

final class NativePocViewController: NSViewController {
  let model = NativeAppModel()
  private var hostingController: NSHostingController<NativeRootView>?

  var onStateChanged: ((String, Bool) -> Void)? {
    didSet {
      model.onStateChanged = onStateChanged
    }
  }

  override func loadView() {
    let rootView = NativeRootView(model: model)
    let hostingController = NSHostingController(rootView: rootView)
    self.hostingController = hostingController
    self.view = NSView()
    self.view.addSubview(hostingController.view)
    hostingController.view.translatesAutoresizingMaskIntoConstraints = false
    NSLayoutConstraint.activate([
      hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
      hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
      hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
      hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
    ])
  }

  override func viewDidLoad() {
    super.viewDidLoad()
    model.onStateChanged = onStateChanged
  }

  func openWindow() {
    view.window?.makeKeyAndOrderFront(nil)
    NSApp.activate(ignoringOtherApps: true)
  }

  func toggleRecordingFromOutside() {
    model.toggleRecording()
  }

  @objc func applicationDidBecomeActive() {
    model.appDidBecomeActive()
  }
}
