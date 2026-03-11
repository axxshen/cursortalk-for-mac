import AppKit
import Foundation

final class SoundFeedback {
  enum Cue {
    case start
    case stop
  }

  func play(_ cue: Cue) {
    let name = cue == .start ? "Glass" : "Tink"
    let path = "/System/Library/Sounds/\(name).aiff"
    NSSound(contentsOfFile: path, byReference: true)?.play()
  }
}
