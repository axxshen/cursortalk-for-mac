import AVFoundation
import ApplicationServices
import AppKit

enum MicrophonePermissionState {
  case authorized
  case denied
  case restricted
  case notDetermined
}

func promptForAccessibilityIfNeeded() {
  let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
  _ = AXIsProcessTrustedWithOptions(options)
}

func hasAccessibilityPermission() -> Bool {
  AXIsProcessTrusted()
}

func hasMicrophonePermission() -> Bool {
  AVCaptureDevice.authorizationStatus(for: .audio) == .authorized
}

func microphonePermissionState() -> MicrophonePermissionState {
  switch AVCaptureDevice.authorizationStatus(for: .audio) {
  case .authorized:
    return .authorized
  case .denied:
    return .denied
  case .restricted:
    return .restricted
  case .notDetermined:
    return .notDetermined
  @unknown default:
    return .denied
  }
}

func requestMicrophonePermission(_ completion: @escaping (Bool) -> Void) {
  AVCaptureDevice.requestAccess(for: .audio) { granted in
    DispatchQueue.main.async {
      completion(granted)
    }
  }
}

func openPrivacySettings(anchor: String) {
  guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?\(anchor)") else {
    return
  }
  NSWorkspace.shared.open(url)
}

func showSetupAlert(title: String, message: String, primaryButton: String = "Continue", secondaryButton: String? = nil) -> NSApplication.ModalResponse {
  let alert = NSAlert()
  alert.messageText = title
  alert.informativeText = message
  alert.alertStyle = .informational
  alert.addButton(withTitle: primaryButton)
  if let secondaryButton {
    alert.addButton(withTitle: secondaryButton)
  }
  return alert.runModal()
}
