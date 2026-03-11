import AVFoundation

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
