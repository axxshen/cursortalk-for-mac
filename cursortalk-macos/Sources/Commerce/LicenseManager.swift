import CryptoKit
import Foundation

struct LicenseAccessState {
  let status: String
  let title: String
  let detail: String
  let canTranscribe: Bool
  let trialDaysRemaining: Int
  let licenseKey: String?
  let customerEmail: String?
  let activationId: String?
  let maxActivations: Int?
  let activeActivations: Int?
}

enum CommerceConfig {
  static let enabled = true
  static let licensingAPIBaseURL = (
    Bundle.main.object(forInfoDictionaryKey: "CURSORTALKLicensingAPIBaseURL") as? String
  ) ?? ""
  static let fallbackTrialDays = 7
}

final class LicenseManager {
  private struct CommerceState: Codable {
    var installationId: String?
    var firstRunAt: String?
    var hardwareId: String?
    var trialStartedAt: String?
    var trialExpiresAt: String?
    var licenseKey: String?
    var lastValidatedAt: String?
    var entitlement: EntitlementPayload?

    enum CodingKeys: String, CodingKey {
      case installationId = "installation_id"
      case firstRunAt = "first_run_at"
      case hardwareId = "hardware_id"
      case trialStartedAt = "trial_started_at"
      case trialExpiresAt = "trial_expires_at"
      case licenseKey = "license_key"
      case lastValidatedAt = "last_validated_at"
      case entitlement
    }
  }

  private struct EntitlementPayload: Codable {
    var status: String?
    var licenseKey: String?
    var customerEmail: String?
    var activationId: String?
    var maxActivations: Int?
    var activeActivations: Int?
    var cacheExpiresAt: String?

    enum CodingKeys: String, CodingKey {
      case status
      case licenseKey = "license_key"
      case customerEmail = "customer_email"
      case activationId = "activation_id"
      case maxActivations = "max_activations"
      case activeActivations = "active_activations"
      case cacheExpiresAt = "cache_expires_at"
    }
  }

  private let stateURL: URL
  private var state: CommerceState
  private var cachedHardwareID: String?

  init(stateURL: URL? = nil) {
    self.stateURL = stateURL ?? Self.defaultStateURL()
    self.state = Self.loadState(from: self.stateURL)
    ensureInstallation()
  }

  func isEnabled() -> Bool {
    CommerceConfig.enabled && !CommerceConfig.licensingAPIBaseURL.isEmpty
  }

  func deviceName() -> String {
    Host.current().localizedName ?? ProcessInfo.processInfo.hostName
  }

  func installationID() -> String {
    state.installationId ?? UUID().uuidString
  }

  func hardwareID() -> String {
    if let cachedHardwareID {
      return cachedHardwareID
    }

    let raw = ioPlatformUUID() ?? [
      deviceName(),
      ProcessInfo.processInfo.operatingSystemVersionString,
      ProcessInfo.processInfo.hostName,
    ].joined(separator: "|")

    let hashed = Self.sha256(raw)
    cachedHardwareID = hashed
    return hashed
  }

  func currentAccessState() -> LicenseAccessState {
    if !isEnabled() {
      return LicenseAccessState(
        status: "dev",
        title: "Commerce disabled",
        detail: "Full access is enabled because licensing is not configured.",
        canTranscribe: true,
        trialDaysRemaining: 0,
        licenseKey: nil,
        customerEmail: nil,
        activationId: nil,
        maxActivations: nil,
        activeActivations: nil
      )
    }

    if let entitlement = state.entitlement,
       entitlement.status == "active",
       let cacheExpiresAt = Self.parseDate(entitlement.cacheExpiresAt),
       cacheExpiresAt > Date() {
      return LicenseAccessState(
        status: "licensed",
        title: "License active",
        detail: "CursorTalk is licensed on this Mac.",
        canTranscribe: true,
        trialDaysRemaining: 0,
        licenseKey: entitlement.licenseKey ?? state.licenseKey,
        customerEmail: entitlement.customerEmail,
        activationId: entitlement.activationId,
        maxActivations: entitlement.maxActivations,
        activeActivations: entitlement.activeActivations
      )
    }

    let trialExpiresAt = Self.parseDate(state.trialExpiresAt)
    let remaining = Self.daysRemaining(until: trialExpiresAt)
    if remaining > 0 {
      let title = "\(remaining) day\(remaining == 1 ? "" : "s") left in trial"
      return LicenseAccessState(
        status: "trial",
        title: title,
        detail: "Full dictation is unlocked during the free trial.",
        canTranscribe: true,
        trialDaysRemaining: remaining,
        licenseKey: state.licenseKey,
        customerEmail: nil,
        activationId: nil,
        maxActivations: nil,
        activeActivations: nil
      )
    }

    return LicenseAccessState(
      status: "expired",
      title: "Trial expired",
      detail: "Buy a license or activate an existing key to continue dictating.",
      canTranscribe: false,
      trialDaysRemaining: 0,
      licenseKey: state.licenseKey,
      customerEmail: nil,
      activationId: nil,
      maxActivations: nil,
      activeActivations: nil
    )
  }

  @discardableResult
  func synchronizeTrial() async -> Bool {
    if isEnabled(), await syncTrialWithServer() {
      return true
    }

    if state.trialExpiresAt != nil {
      return true
    }

    let now = Date()
    state.hardwareId = hardwareID()
    state.trialStartedAt = Self.isoString(now)
    state.trialExpiresAt = Self.isoString(now.addingTimeInterval(Double(max(1, CommerceConfig.fallbackTrialDays)) * 86_400))
    saveState()
    return true
  }

  func refreshEntitlement(force: Bool) async -> LicenseAccessState {
    if !isEnabled() {
      return currentAccessState()
    }

    if !force,
       let entitlement = state.entitlement,
       let cacheExpiresAt = Self.parseDate(entitlement.cacheExpiresAt),
       cacheExpiresAt > Date().addingTimeInterval(12 * 3_600) {
      return currentAccessState()
    }

    let payload: [String: Any] = [
      "installation_id": installationID(),
      "device_name": deviceName(),
      "hardware_id": hardwareID(),
      "license_key": state.licenseKey as Any,
    ]

    do {
      let response = try await postJSON(path: "/license-refresh", payload: payload)
      updateFromServerAccess(response["access"] as? [String: Any])
    } catch {
      return currentAccessState()
    }

    return currentAccessState()
  }

  func activateLicense(_ licenseKey: String) async throws -> LicenseAccessState {
    let response = try await postJSON(
      path: "/license-activate",
      payload: [
        "license_key": licenseKey.trimmingCharacters(in: .whitespacesAndNewlines),
        "installation_id": installationID(),
        "device_name": deviceName(),
        "hardware_id": hardwareID(),
      ]
    )
    updateFromServerAccess(response["access"] as? [String: Any])
    return currentAccessState()
  }

  func deactivateCurrentDevice() async throws -> LicenseAccessState {
    guard let licenseKey = state.licenseKey, !licenseKey.isEmpty else {
      return currentAccessState()
    }

    let response = try await postJSON(
      path: "/license-deactivate",
      payload: [
        "license_key": licenseKey,
        "installation_id": installationID(),
      ]
    )

    if (response["ok"] as? Bool) == true {
      state.entitlement = nil
      saveState()
    }

    return currentAccessState()
  }

  func createCheckoutURL() async throws -> URL {
    let response = try await postJSON(
      path: "/checkout-create",
      payload: [
        "installation_id": installationID(),
        "device_name": deviceName(),
        "hardware_id": hardwareID(),
      ]
    )

    guard let raw = response["checkout_url"] as? String,
          let url = URL(string: raw) else {
      throw NSError(domain: "CursorTalkCommerce", code: 10, userInfo: [NSLocalizedDescriptionKey: "Checkout URL was missing."])
    }
    return url
  }

  func createCustomerPortalURL() async throws -> URL {
    let response = try await postJSON(
      path: "/customer-portal",
      payload: [
        "license_key": state.licenseKey as Any,
        "installation_id": installationID(),
      ]
    )

    guard let raw = response["portal_url"] as? String,
          let url = URL(string: raw) else {
      throw NSError(domain: "CursorTalkCommerce", code: 11, userInfo: [NSLocalizedDescriptionKey: "Billing portal URL was missing."])
    }
    return url
  }

  private func ensureInstallation() {
    var changed = false

    if state.installationId == nil || state.installationId?.isEmpty == true {
      state.installationId = UUID().uuidString
      changed = true
    }

    if state.firstRunAt == nil {
      state.firstRunAt = Self.isoString(Date())
      changed = true
    }

    if state.hardwareId == nil {
      state.hardwareId = hardwareID()
      changed = true
    }

    if changed {
      saveState()
    }
  }

  private func syncTrialWithServer() async -> Bool {
    do {
      let response = try await postJSON(
        path: "/trial-start",
        payload: [
          "hardware_id": hardwareID(),
          "installation_id": installationID(),
          "device_name": deviceName(),
        ]
      )

      guard let trial = response["trial"] as? [String: Any] else {
        return false
      }

      state.hardwareId = trial["hardware_id"] as? String ?? hardwareID()
      if let started = trial["trial_started_at"] as? String {
        state.trialStartedAt = started
      }
      if let expires = trial["trial_expires_at"] as? String {
        state.trialExpiresAt = expires
      }
      saveState()
      return true
    } catch {
      return false
    }
  }

  private func updateFromServerAccess(_ access: [String: Any]?) {
    guard let access else { return }

    if let licenseKey = access["license_key"] as? String, !licenseKey.isEmpty {
      state.licenseKey = licenseKey
    }

    state.entitlement = EntitlementPayload(
      status: access["status"] as? String,
      licenseKey: access["license_key"] as? String,
      customerEmail: access["customer_email"] as? String,
      activationId: access["activation_id"] as? String,
      maxActivations: access["max_activations"] as? Int,
      activeActivations: access["active_activations"] as? Int,
      cacheExpiresAt: access["cache_expires_at"] as? String
    )
    state.lastValidatedAt = Self.isoString(Date())
    saveState()
  }

  private func postJSON(path: String, payload: [String: Any]) async throws -> [String: Any] {
    guard let url = URL(string: CommerceConfig.licensingAPIBaseURL + path) else {
      throw NSError(domain: "CursorTalkCommerce", code: 1, userInfo: [NSLocalizedDescriptionKey: "Licensing URL is invalid."])
    }

    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.setValue("application/json", forHTTPHeaderField: "Accept")
    request.httpBody = try JSONSerialization.data(withJSONObject: payload)

    let (data, response) = try await URLSession.shared.data(for: request)
    guard let http = response as? HTTPURLResponse else {
      throw NSError(domain: "CursorTalkCommerce", code: 2, userInfo: [NSLocalizedDescriptionKey: "Licensing service did not return an HTTP response."])
    }

    let jsonObject = try JSONSerialization.jsonObject(with: data)
    guard let dictionary = jsonObject as? [String: Any] else {
      throw NSError(domain: "CursorTalkCommerce", code: 3, userInfo: [NSLocalizedDescriptionKey: "Licensing service returned invalid JSON."])
    }

    if !(200...299).contains(http.statusCode) || ((dictionary["ok"] as? Bool) == false) {
      let message = dictionary["error"] as? String ?? "Licensing request failed."
      throw NSError(domain: "CursorTalkCommerce", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: message])
    }

    return dictionary
  }

  private func saveState() {
    do {
      let directory = stateURL.deletingLastPathComponent()
      try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true, attributes: nil)
      let encoder = JSONEncoder()
      encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
      let data = try encoder.encode(state)
      try data.write(to: stateURL, options: .atomic)
    } catch {
      fputs("Failed to save commerce state.\n", stderr)
    }
  }

  private static func loadState(from url: URL) -> CommerceState {
    guard let data = try? Data(contentsOf: url) else {
      return CommerceState()
    }
    let decoder = JSONDecoder()
    return (try? decoder.decode(CommerceState.self, from: data)) ?? CommerceState()
  }

  private static func defaultStateURL() -> URL {
    let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
    let folderName = Bundle.main.bundleIdentifier ?? (Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "CursorTalk")
    return appSupport.appendingPathComponent(folderName, isDirectory: true).appendingPathComponent("commerce.json")
  }

  private static func parseDate(_ raw: String?) -> Date? {
    guard let raw else { return nil }
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
    if let date = formatter.date(from: raw) {
      return date
    }
    formatter.formatOptions = [.withInternetDateTime]
    return formatter.date(from: raw)
  }

  private static func isoString(_ date: Date) -> String {
    let formatter = ISO8601DateFormatter()
    formatter.formatOptions = [.withInternetDateTime]
    return formatter.string(from: date)
  }

  private static func daysRemaining(until date: Date?) -> Int {
    guard let date else { return 0 }
    let seconds = date.timeIntervalSinceNow
    guard seconds > 0 else { return 0 }
    return max(1, Int(ceil(seconds / 86_400)))
  }

  private func ioPlatformUUID() -> String? {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: "/usr/sbin/ioreg")
    process.arguments = ["-rd1", "-c", "IOPlatformExpertDevice"]

    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = Pipe()

    do {
      try process.run()
      process.waitUntilExit()
      guard process.terminationStatus == 0 else { return nil }
      let data = pipe.fileHandleForReading.readDataToEndOfFile()
      guard let output = String(data: data, encoding: .utf8) else { return nil }
      let pattern = #""IOPlatformUUID"\s*=\s*"([^"]+)""#
      guard let regex = try? NSRegularExpression(pattern: pattern) else { return nil }
      let range = NSRange(output.startIndex..<output.endIndex, in: output)
      guard let match = regex.firstMatch(in: output, range: range),
            let valueRange = Range(match.range(at: 1), in: output) else {
        return nil
      }
      return String(output[valueRange]).trimmingCharacters(in: .whitespacesAndNewlines)
    } catch {
      return nil
    }
  }

  private static func sha256(_ input: String) -> String {
    guard let data = input.data(using: .utf8) else { return input }
    return SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
  }
}
