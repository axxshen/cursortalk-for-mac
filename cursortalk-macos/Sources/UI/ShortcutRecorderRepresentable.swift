import SwiftUI

struct ShortcutRecorderRepresentable: NSViewRepresentable {
  @ObservedObject var model: NativeAppModel

  func makeNSView(context: Context) -> ShortcutRecorderField {
    let field = ShortcutRecorderField(frame: .zero, hotkey: model.currentHotkey)
    field.onChange = { hotkey in
      model.updateHotkey(hotkey)
    }
    field.onRecordingStateChange = { isRecording in
      model.setShortcutRecording(isRecording)
    }
    return field
  }

  func updateNSView(_ nsView: ShortcutRecorderField, context: Context) {
    if nsView.recordedHotkey != model.currentHotkey {
      nsView.setRecordedHotkey(model.currentHotkey)
    }
  }
}
