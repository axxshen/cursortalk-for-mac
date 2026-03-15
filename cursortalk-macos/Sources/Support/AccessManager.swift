import Foundation

struct AppAccessState {
  let title: String
  let detail: String
  let canTranscribe: Bool
}

final class AccessManager {
  func currentState() -> AppAccessState {
    .freeBeta
  }

  func refresh(force: Bool) async -> AppAccessState {
    _ = force
    return currentState()
  }
}

private extension AppAccessState {
  static let freeBeta = AppAccessState(
    title: "Free beta access",
    detail: "All core dictation features are currently unlocked for everyone.",
    canTranscribe: true
  )
}
