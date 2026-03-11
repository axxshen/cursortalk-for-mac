import AVFoundation
import Foundation

final class NativePocEngine: @unchecked Sendable {
  private lazy var recognizer: SherpaOnnxOfflineRecognizer = {
    let bundle = Bundle.main
    guard let model = bundle.path(forResource: "model.int8", ofType: "onnx"),
      let tokens = bundle.path(forResource: "tokens", ofType: "txt")
    else {
      fatalError("Missing bundled SenseVoice model resources.")
    }

    let senseVoiceConfig = sherpaOnnxOfflineSenseVoiceModelConfig(
      model: model,
      useInverseTextNormalization: true
    )

    let modelConfig = sherpaOnnxOfflineModelConfig(
      tokens: tokens,
      debug: 0,
      senseVoice: senseVoiceConfig
    )

    let featConfig = sherpaOnnxFeatureConfig(sampleRate: 16000, featureDim: 80)
    var config = sherpaOnnxOfflineRecognizerConfig(
      featConfig: featConfig,
      modelConfig: modelConfig
    )

    return SherpaOnnxOfflineRecognizer(config: &config)
  }()

  func transcribe(samples: [Float], sampleRate: Int) -> SherpaOnnxOfflineRecongitionResult {
    recognizer.decode(samples: samples, sampleRate: sampleRate)
  }

  func transcribe(url: URL) throws -> SherpaOnnxOfflineRecongitionResult {
    let audioFile = try AVAudioFile(forReading: url)
    let audioFormat = audioFile.processingFormat

    guard audioFormat.channelCount == 1 else {
      throw NSError(
        domain: "CursorTalkNativePoc",
        code: 2,
        userInfo: [NSLocalizedDescriptionKey: "Only mono audio is supported. Got \(audioFormat.channelCount) channels."]
      )
    }

    guard audioFormat.commonFormat == .pcmFormatFloat32 else {
      throw NSError(
        domain: "CursorTalkNativePoc",
        code: 3,
        userInfo: [NSLocalizedDescriptionKey: "Only Float32 PCM audio is supported in this PoC."]
      )
    }

    let frameCount = AVAudioFrameCount(audioFile.length)
    guard let buffer = AVAudioPCMBuffer(pcmFormat: audioFormat, frameCapacity: frameCount) else {
      throw NSError(
        domain: "CursorTalkNativePoc",
        code: 4,
        userInfo: [NSLocalizedDescriptionKey: "Failed to allocate audio buffer."]
      )
    }

    try audioFile.read(into: buffer)
    return transcribe(samples: buffer.array(), sampleRate: Int(audioFormat.sampleRate))
  }
}
