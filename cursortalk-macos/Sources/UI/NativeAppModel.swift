import AppKit
import Foundation

@MainActor
final class NativeAppModel: ObservableObject {
  enum Tab: String, CaseIterable, Identifiable {
    case home = "Home"
    case shortcut = "Shortcut"
    case permissions = "Permissions"

    var id: String { rawValue }

    var symbol: String {
      switch self {
      case .home: return "house"
      case .shortcut: return "command"
      case .permissions: return "checkmark.shield"
      }
    }
  }

  @Published var selectedTab: Tab = .home
  @Published var shortcutDisplay: String
  @Published var shortcutHint: String
  @Published var microphoneStatus: String = "Checking…"
  @Published var accessibilityStatus: String = "Checking…"
  @Published var permissionsSummary: String = ""
  @Published var homeTitle: String = "Welcome"
  @Published var homeSubtitle: String = ""
  @Published var accessTitle: String = "Checking access…"
  @Published var accessDetail: String = ""
  @Published var isRecording: Bool = false
  @Published var currentHotkey: HotkeyDefinition
  @Published var isReadyToDictate: Bool = false
  @Published var showsOnboarding: Bool = false
  @Published var onboardingDismissed: Bool = false

  let repositoryURL = URL(string: "https://github.com/axxshen/cursortalk")!
  let agplLicenseURL = URL(string: "https://www.gnu.org/licenses/agpl-3.0.html")!
  let commercialLicenseURL = URL(string: "mailto:support@cursortalk.app?subject=CursorTalk%20Commercial%20License")!

  var onStateChanged: ((String, Bool) -> Void)?

  private let engine = NativePocEngine()
  private let recorder = AudioCaptureManager()
  private let inserter = TextInserter()
  private let soundFeedback = SoundFeedback()
  private let accessManager = AccessManager()
  private let recordingTailCaptureDelay: TimeInterval = 0.18
  private var hotkeyManager: HotkeyManager?
  private var permissionRefreshTimer: Timer?
  private var didAutoRequestMicrophone = false
  private var hasShownFirstLaunchPrompt = false
  private var isFinishingRecording = false
  private let onboardingDefaultsKey = "CursorTalkNativeOnboardingDismissed"
  private var accessState = AppAccessState(
    title: "Free beta access",
    detail: "All core dictation features are currently unlocked for everyone.",
    canTranscribe: true
  )

  init() {
    let hotkey = HotkeyDefinition.current()
    currentHotkey = hotkey
    shortcutDisplay = hotkey.display
    shortcutHint = "Current shortcut: \(hotkey.display)"
    onboardingDismissed = UserDefaults.standard.bool(forKey: onboardingDefaultsKey)
    applyAccessState(accessManager.currentState())
  }

  func configureHotkeyIfNeeded() {
    guard hotkeyManager == nil else { return }

    do {
      let manager = HotkeyManager(hotkey: currentHotkey) { [weak self] in
        DispatchQueue.main.async {
          self?.toggleRecording()
        }
      }
      try manager.register()
      hotkeyManager = manager
      refreshStatusLabels()
      setStatus("Ready")
    } catch {
      showError(error.localizedDescription)
    }
  }

  func onAppear() {
    configureHotkeyIfNeeded()
    automaticallyRequestMicrophoneIfNeeded()
    startPermissionRefreshTimer()
    refreshStatusLabels()

    Task {
      applyAccessState(await accessManager.refresh(force: false))
      refreshOnboarding()
    }
  }

  func onDisappear() {
    stopPermissionRefreshTimer()
  }

  func updateHotkey(_ hotkey: HotkeyDefinition) {
    do {
      try hotkeyManager?.update(hotkey: hotkey)
      currentHotkey = hotkey
      currentHotkey.persist()
      shortcutDisplay = hotkey.display
      shortcutHint = "Current shortcut: \(hotkey.display)"
      refreshStatusLabels()
      setStatus("Shortcut updated to \(hotkey.display).")
    } catch {
      showError(error.localizedDescription)
    }
  }

  func setShortcutRecording(_ isRecording: Bool) {
    shortcutHint = isRecording ? "Press the shortcut you want to use" : "Current shortcut: \(currentHotkey.display)"
  }

  func toggleRecording() {
    guard !isFinishingRecording else { return }

    if recorder.isRecording {
      finishRecording()
    } else {
      startRecording()
    }
  }

  func requestMicrophone() {
    switch microphonePermissionState() {
    case .authorized:
      refreshStatusLabels()
    case .notDetermined:
      _ = showSetupAlert(
        title: "CursorTalk Needs the Microphone",
        message: "The next macOS prompt lets CursorTalk hear your voice. After you allow it once, the shortcut can start dictation immediately."
      )
      requestMicrophonePermission { [weak self] granted in
        guard let self else { return }
        self.refreshStatusLabels()
        if granted {
          self.setStatus("Microphone access granted.")
        } else {
          self.showError("Microphone access is required before recording.")
        }
      }
    case .denied:
      openPrivacySettings(anchor: "Privacy_Microphone")
      setStatus("Microphone Settings opened.")
    case .restricted:
      showError("This Mac is restricting microphone access.")
    }
  }

  func openAccessibilitySetup() {
    promptForAccessibilityIfNeeded()
    openPrivacySettings(anchor: "Privacy_Accessibility")
    setStatus("Accessibility Settings opened.")
    DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak self] in
      self?.refreshStatusLabels()
    }
  }

  func appDidBecomeActive() {
    refreshStatusLabels()
    Task {
      applyAccessState(await accessManager.refresh(force: false))
      refreshOnboarding()
    }
  }

  func openTab(_ tab: Tab) {
    selectedTab = tab
  }

  var versionDescription: String {
    let shortVersion =
      Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "0.0.0"
    let build =
      Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
    return "Version \(shortVersion) (\(build))"
  }

  var aboutSummary: String {
    "CursorTalk is dual-licensed under AGPL-3.0-or-later for open-source use, with separate commercial licenses available for proprietary use."
  }

  func dismissOnboarding() {
    onboardingDismissed = true
    showsOnboarding = false
    UserDefaults.standard.set(true, forKey: onboardingDefaultsKey)
  }

  func continueOnboarding() {
    if !isMicrophoneGranted {
      selectedTab = .permissions
      requestMicrophone()
      return
    }
    if !isAccessibilityGranted {
      selectedTab = .permissions
      openAccessibilitySetup()
      return
    }
    dismissOnboarding()
  }

  private func startRecording() {
    guard !isFinishingRecording else { return }

    switch microphonePermissionState() {
    case .authorized:
      break
    case .notDetermined:
      requestMicrophone()
      return
    case .denied:
      openPrivacySettings(anchor: "Privacy_Microphone")
      showError("Turn on microphone access in System Settings before dictating.")
      return
    case .restricted:
      showError("This Mac is restricting microphone access.")
      return
    }

    guard hasAccessibilityPermission() else {
      selectedTab = .permissions
      openAccessibilitySetup()
      showError("Turn on Accessibility so CursorTalk can type into other apps.")
      return
    }

    do {
      try recorder.start()
      soundFeedback.play(.start)
      isRecording = true
      setStatus("Recording")
      onStateChanged?("Recording", true)
    } catch {
      showError(error.localizedDescription)
    }
  }

  private func finishRecording() {
    guard !isFinishingRecording else { return }

    isFinishingRecording = true
    homeTitle = "Finishing"
    homeSubtitle = "Capturing the last bit of speech before transcribing."
    setStatus("Finishing")
    onStateChanged?("Finishing", true)

    let engine = self.engine
    recorder.stop(after: recordingTailCaptureDelay) { [weak self] result in
      guard let self else { return }

      self.soundFeedback.play(.stop)
      self.isRecording = false
      self.isFinishingRecording = false
      self.onStateChanged?("Transcribing", false)

      let audioURL: URL
      switch result {
      case .success(let url):
        audioURL = url
      case .failure(let error):
        self.showError(error.localizedDescription)
        return
      }

      self.setStatus("Transcribing")
      DispatchQueue.global(qos: .userInitiated).async { [weak self] in
        guard let self else { return }
        defer {
          try? FileManager.default.removeItem(at: audioURL)
        }

        do {
          let result = try engine.transcribe(url: audioURL)
          DispatchQueue.main.async {
            self.handle(result: result)
          }
        } catch {
          DispatchQueue.main.async {
            self.showError(error.localizedDescription)
          }
        }
      }
    }
  }

  private func handle(result: SherpaOnnxOfflineRecongitionResult) {
    let text = result.text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !text.isEmpty else {
      showError("No text was recognized.")
      return
    }

    do {
      try inserter.insert(text)
      setStatus("Ready")
      homeSubtitle = "Inserted text into the focused app."
      onStateChanged?("Ready", false)
    } catch {
      showError(error.localizedDescription)
    }
  }

  private func automaticallyRequestMicrophoneIfNeeded() {
    guard !didAutoRequestMicrophone else { return }
    didAutoRequestMicrophone = true
    guard microphonePermissionState() == .notDetermined else { return }
    guard !hasShownFirstLaunchPrompt else { return }
    hasShownFirstLaunchPrompt = true

    let response = showSetupAlert(
      title: "Allow Microphone Access",
      message: "CursorTalk needs microphone access so the shortcut can immediately start listening. macOS will show its permission prompt next.",
      primaryButton: "Continue",
      secondaryButton: "Not Now"
    )

    guard response == .alertFirstButtonReturn else { return }
    requestMicrophonePermission { [weak self] granted in
      guard let self else { return }
      self.refreshStatusLabels()
      if granted {
        self.setStatus("Microphone access granted.")
      }
    }
  }

  private func startPermissionRefreshTimer() {
    guard permissionRefreshTimer == nil else { return }
    permissionRefreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
      Task { @MainActor in
        self?.refreshStatusLabels()
      }
    }
  }

  private func stopPermissionRefreshTimer() {
    permissionRefreshTimer?.invalidate()
    permissionRefreshTimer = nil
  }

  private func refreshStatusLabels() {
    let micState = microphonePermissionState()
    let accessibilityGranted = hasAccessibilityPermission()

    microphoneStatus = {
      switch micState {
      case .authorized:
        return "Granted"
      case .notDetermined:
        return "Allow"
      case .denied:
        return "Open Settings"
      case .restricted:
        return "Restricted"
      }
    }()

    accessibilityStatus = accessibilityGranted ? "Granted" : "Open Settings"
    isReadyToDictate = accessState.canTranscribe && micState == .authorized && accessibilityGranted
    permissionsSummary = isReadyToDictate
      ? "Setup complete. CursorTalk is ready from any app."
      : "Grant both permissions once so CursorTalk can listen and insert text."

    shortcutDisplay = currentHotkey.display
    if !shortcutHint.contains("Press the shortcut") {
      shortcutHint = "Current shortcut: \(currentHotkey.display)"
    }

    if isFinishingRecording {
      homeTitle = "Finishing"
      homeSubtitle = "Capturing the last bit of speech before transcribing."
    } else if recorder.isRecording {
      homeTitle = "Recording"
      homeSubtitle = "Press \(currentHotkey.display) again to stop and insert the final text."
    } else if !accessState.canTranscribe {
      homeTitle = accessState.title
      homeSubtitle = accessState.detail
    } else if isReadyToDictate {
      if homeTitle != "Needs Attention" {
        homeTitle = "Ready"
      }
      if homeSubtitle.isEmpty || homeSubtitle == "Finish setup once, then use \(currentHotkey.display) from any app." {
        homeSubtitle = "Press \(currentHotkey.display) from anywhere to start dictation, then press it again to insert the text."
      }
    } else {
      if homeTitle != "Needs Attention" {
        homeTitle = "Setup Required"
      }
      homeSubtitle = "Finish setup once, then use \(currentHotkey.display) from any app."
    }
  }

  private func applyAccessState(_ access: AppAccessState) {
    accessState = access
    accessTitle = access.title
    accessDetail = access.detail
    refreshStatusLabels()
  }

  var isMicrophoneGranted: Bool {
    microphoneStatus == "Granted"
  }

  var isAccessibilityGranted: Bool {
    accessibilityStatus == "Granted"
  }

  var setupChecklist: [(String, Bool)] {
    [
      ("Microphone access", isMicrophoneGranted),
      ("Accessibility access", isAccessibilityGranted),
    ]
  }

  private func setStatus(_ value: String) {
    homeTitle = value
  }

  private func showError(_ message: String) {
    homeTitle = "Needs Attention"
    homeSubtitle = message
    onStateChanged?("Needs attention", recorder.isRecording)
  }

  private func refreshOnboarding() {
    guard !onboardingDismissed else {
      showsOnboarding = false
      return
    }

    showsOnboarding = !isReadyToDictate
  }
}
