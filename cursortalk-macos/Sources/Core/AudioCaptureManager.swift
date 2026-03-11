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
  private let converterLock = NSLock()
  private let lock = NSLock()
  private let stopQueue = DispatchQueue(label: "CursorTalk.AudioCaptureManager.stop")
  private var samples: [Float] = []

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

    self.converter = converter
    self.audioEngine = engine
    self.samples = []

    inputNode.installTap(onBus: 0, bufferSize: 1024, format: inputFormat) { [weak self] buffer, _ in
      self?.consume(buffer: buffer)
    }

    engine.prepare()
    try engine.start()
    isRecording = true
  }

  func stop(after tailCaptureDelay: TimeInterval = 0, completion: @escaping ([Float]) -> Void) {
    let delay = max(0, tailCaptureDelay)
    stopQueue.asyncAfter(deadline: .now() + delay) { [weak self] in
      guard let self else {
        DispatchQueue.main.async {
          completion([])
        }
        return
      }

      let captured = self.stopSynchronously()
      DispatchQueue.main.async {
        completion(captured)
      }
    }
  }

  private func stopSynchronously() -> [Float] {
    guard isRecording, let engine = audioEngine else { return [] }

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

    lock.lock()
    let captured = samples
    samples = []
    lock.unlock()

    return captured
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

    let chunk = converted.array()
    if chunk.isEmpty { return }

    append(chunk)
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

      let chunk = converted.array()
      if !chunk.isEmpty {
        append(chunk)
      }

      if status != .haveData || chunk.isEmpty {
        return
      }
    }
  }

  private func append(_ chunk: [Float]) {
    lock.lock()
    samples.append(contentsOf: chunk)
    lock.unlock()
  }
}
