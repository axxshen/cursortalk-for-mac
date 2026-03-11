import AVFoundation
import Foundation

extension AudioBuffer {
  func array() -> [Float] {
    Array(UnsafeBufferPointer(self))
  }
}

extension AVAudioPCMBuffer {
  func array() -> [Float] {
    self.audioBufferList.pointee.mBuffers.array()
  }
}

func usage() {
  let name = (CommandLine.arguments.first as NSString?)?.lastPathComponent ?? "cursortalk-cli"
  print("Usage: \(name) [audio.wav]")
}

func executableDirectory() -> String {
  let executable = CommandLine.arguments.first ?? FileManager.default.currentDirectoryPath
  return (executable as NSString).deletingLastPathComponent
}

func resolvePath(_ value: String) -> String {
  let url = URL(fileURLWithPath: value)
  if url.path.hasPrefix("/") {
    return url.standardized.path
  }

  let cwd = FileManager.default.currentDirectoryPath
  return URL(fileURLWithPath: value, relativeTo: URL(fileURLWithPath: cwd)).standardizedFileURL.path
}

func defaultAudioPath() -> String {
  let localSample = URL(fileURLWithPath: "sample.aiff", relativeTo: URL(fileURLWithPath: executableDirectory())).standardizedFileURL.path
  if FileManager.default.fileExists(atPath: localSample) {
    return localSample
  }

  return resolvePath("Resources/Model/test_wavs/zh.wav")
}

func buildRecognizer() -> SherpaOnnxOfflineRecognizer {
  let model = resolvePath("Resources/Model/model.int8.onnx")
  let tokens = resolvePath("Resources/Model/tokens.txt")

  let senseVoiceConfig = sherpaOnnxOfflineSenseVoiceModelConfig(
    model: model,
    useInverseTextNormalization: true
  )

  let modelConfig = sherpaOnnxOfflineModelConfig(
    tokens: tokens,
    debug: 0,
    senseVoice: senseVoiceConfig
  )

  let featConfig = sherpaOnnxFeatureConfig(
    sampleRate: 16000,
    featureDim: 80
  )

  var config = sherpaOnnxOfflineRecognizerConfig(
    featConfig: featConfig,
    modelConfig: modelConfig
  )

  return SherpaOnnxOfflineRecognizer(config: &config)
}

func loadAudio(_ path: String) throws -> (samples: [Float], sampleRate: Int, format: AVAudioFormat) {
  let fileURL = URL(fileURLWithPath: path)
  let audioFile = try AVAudioFile(forReading: fileURL)
  let audioFormat = audioFile.processingFormat

  guard audioFormat.channelCount == 1 else {
    throw NSError(
      domain: "CursorTalkSwiftPoC",
      code: 2,
      userInfo: [NSLocalizedDescriptionKey: "Only mono audio is supported in this PoC. Got \(audioFormat.channelCount) channels."]
    )
  }

  guard audioFormat.commonFormat == .pcmFormatFloat32 else {
    throw NSError(
      domain: "CursorTalkSwiftPoC",
      code: 3,
      userInfo: [NSLocalizedDescriptionKey: "Only Float32 PCM audio is supported in this PoC. Got format \(audioFormat.commonFormat.rawValue)."]
    )
  }

  let frameCount = AVAudioFrameCount(audioFile.length)
  guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount) else {
    throw NSError(
      domain: "CursorTalkSwiftPoC",
      code: 4,
      userInfo: [NSLocalizedDescriptionKey: "Failed to allocate audio buffer."]
    )
  }

  try audioFile.read(into: buffer)
  return (samples: buffer.array(), sampleRate: Int(audioFormat.sampleRate), format: audioFormat)
}

func run() throws {
  if CommandLine.arguments.contains("--help") || CommandLine.arguments.contains("-h") {
    usage()
    return
  }

  let recognizer = buildRecognizer()
  let audioPath = CommandLine.arguments.count > 1 ? resolvePath(CommandLine.arguments[1]) : defaultAudioPath()

  guard FileManager.default.fileExists(atPath: audioPath) else {
    throw NSError(
      domain: "CursorTalkSwiftPoC",
      code: 1,
      userInfo: [NSLocalizedDescriptionKey: "Audio file not found: \(audioPath)"]
    )
  }

  let modelPath = resolvePath("Resources/Model/model.int8.onnx")
  print("Model: \(modelPath)")
  print("Audio: \(audioPath)")

  let loaded = try loadAudio(audioPath)
  let result = recognizer.decode(samples: loaded.samples, sampleRate: loaded.sampleRate)

  print("")
  print("Recognized text:")
  print(result.text)

  if !result.timestamps.isEmpty {
    print("")
    print("Timestamps:")
    print(result.timestamps)
  }
}

@main
struct App {
  static func main() {
    do {
      try run()
    } catch {
      fputs("Error: \(error.localizedDescription)\n", stderr)
      exit(1)
    }
  }
}
