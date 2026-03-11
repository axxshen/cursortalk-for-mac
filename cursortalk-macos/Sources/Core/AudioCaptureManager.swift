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
  private let lock = NSLock()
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

  func stop() -> [Float] {
    guard isRecording, let engine = audioEngine else { return [] }

    engine.inputNode.removeTap(onBus: 0)
    engine.stop()
    isRecording = false
    audioEngine = nil
    converter = nil

    lock.lock()
    let captured = samples
    samples = []
    lock.unlock()

    return captured
  }

  private func consume(buffer: AVAudioPCMBuffer) {
    guard let converter else { return }
    let ratio = targetFormat.sampleRate / buffer.format.sampleRate
    let capacity = max(1, AVAudioFrameCount(Double(buffer.frameLength) * ratio + 256))
    guard let converted = AVAudioPCMBuffer(pcmFormat: targetFormat, frameCapacity: capacity) else { return }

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
    guard error == nil else { return }
    guard status == .haveData || status == .inputRanDry || status == .endOfStream else { return }

    let chunk = converted.array()
    if chunk.isEmpty { return }

    lock.lock()
    samples.append(contentsOf: chunk)
    lock.unlock()
  }
}
