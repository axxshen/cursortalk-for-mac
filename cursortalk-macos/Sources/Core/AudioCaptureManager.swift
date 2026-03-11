import AVFoundation
import Foundation

final class AudioCaptureManager {
  private let targetFormat = AVAudioFormat(
    commonFormat: .pcmFormatFloat32,
    sampleRate: 16000,
    channels: 1,
    interleaved: false
  )!

  private var audioEngine: AVAudioEngine?
  private var converter: AVAudioConverter?
  private var recordingFile: AVAudioFile?
  private var recordingURL: URL?
  private var recordingError: Error?
  private let converterLock = NSLock()
  private let fileLock = NSLock()
  private let stopQueue = DispatchQueue(label: "CursorTalk.AudioCaptureManager.stop")

  var isRecording = false

  func start() throws {
    guard !isRecording else { return }

    let engine = AVAudioEngine()
    let inputNode = engine.inputNode
    let inputFormat = inputNode.outputFormat(forBus: 0)
    guard let converter = AVAudioConverter(from: inputFormat, to: targetFormat) else {
      throw NSError(
        domain: "CursorTalkNativePoc",
        code: 10,
        userInfo: [NSLocalizedDescriptionKey: "Failed to create AVAudioConverter."]
      )
    }

    if let existingURL = recordingURL {
      Self.removeRecordingFile(at: existingURL)
    }

    let recordingURL = Self.makeRecordingURL()
    let recordingFile = try AVAudioFile(
      forWriting: recordingURL,
      settings: targetFormat.settings,
      commonFormat: .pcmFormatFloat32,
      interleaved: false
    )

    self.converter = converter
    self.audioEngine = engine
    self.recordingURL = recordingURL
    self.recordingFile = recordingFile
    self.recordingError = nil

    inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
      self?.consume(buffer: buffer)
    }

    engine.prepare()
    try engine.start()
    isRecording = true
  }

  func stop(
    after tailCaptureDelay: TimeInterval = 0,
    completion: @escaping (Result<URL, Error>) -> Void
  ) {
    let delay = max(0, tailCaptureDelay)
    stopQueue.asyncAfter(deadline: .now() + delay) { [weak self] in
      guard let self else {
        DispatchQueue.main.async {
          completion(.failure(Self.error("Recording stopped unexpectedly.")))
        }
        return
      }

      let result: Result<URL, Error>
      do {
        let audioURL = try self.stopSynchronously()
        result = .success(audioURL)
      } catch {
        result = .failure(error)
      }
      DispatchQueue.main.async {
        completion(result)
      }
    }
  }

  private func stopSynchronously() throws -> URL {
    guard isRecording, let engine = audioEngine else {
      throw Self.error("No recording is in progress.")
    }

    engine.inputNode.removeTap(onBus: 0)
    engine.stop()

    converterLock.lock()
    if let converter {
      drain(converter)
    }
    isRecording = false
    audioEngine = nil
    converter = nil
    converterLock.unlock()

    fileLock.lock()
    let fileURL = recordingURL
    let writeError = recordingError
    recordingFile = nil
    recordingURL = nil
    recordingError = nil
    fileLock.unlock()

    if let writeError {
      if let fileURL {
        Self.removeRecordingFile(at: fileURL)
      }
      throw writeError
    }

    guard let fileURL else {
      throw Self.error("The recording file could not be created.")
    }

    return fileURL
  }

  private func consume(buffer: AVAudioPCMBuffer) {
    converterLock.lock()
    guard let converter else {
      converterLock.unlock()
      return
    }
    let ratio = targetFormat.sampleRate / buffer.format.sampleRate
    let capacity = max(1, AVAudioFrameCount(Double(buffer.frameLength) * ratio + 256))
    guard let converted = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: capacity) else {
      converterLock.unlock()
      return
    }

    var newBufferAvailable = true
    let inputBlock: AVAudioConverterInputBlock = { _, outStatus in
      if newBufferAvailable {
        outStatus.pointee = .haveData
        newBufferAvailable = false
        return buffer
      } else {
        outStatus.pointee = .noDataNow
        return nil
      }
    }

    var error: NSError?
    let status = converter.convert(to: converted, error: &error, withInputFrom: inputBlock)
    converterLock.unlock()
    guard error == nil else { return }
    guard status == .haveData || status == .inputRanDry || status == .endOfStream else { return }
    write(converted)
  }

  private func drain(_ converter: AVAudioConverter) {
    while true {
      guard let converted = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: 2048) else { return }

      let inputBlock: AVAudioConverterInputBlock = { _, outStatus in
        outStatus.pointee = .endOfStream
        return nil
      }

      var error: NSError?
      let status = converter.convert(to: converted, error: &error, withInputFrom: inputBlock)
      guard error == nil else { return }

      write(converted)

      if status != .haveData || converted.frameLength == 0 {
        return
      }
    }
  }

  private func write(_ buffer: AVAudioPCMBuffer) {
    guard buffer.frameLength > 0 else { return }

    fileLock.lock()
    defer { fileLock.unlock() }

    guard recordingError == nil, let recordingFile else { return }

    do {
      try recordingFile.write(from: buffer)
    } catch {
      recordingError = error
    }
  }

  private static func makeRecordingURL() -> URL {
    FileManager.default.temporaryDirectory
      .appendingPathComponent("CursorTalk-\(UUID().uuidString)")
      .appendingPathExtension("caf")
  }

  private static func removeRecordingFile(at url: URL) {
    try? FileManager.default.removeItem(at: url)
  }

  private static func error(_ description: String) -> NSError {
    NSError(
      domain: "CursorTalkNativePoc",
      code: 11,
      userInfo: [NSLocalizedDescriptionKey: description]
    )
  }
}
