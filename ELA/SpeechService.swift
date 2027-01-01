import AVFoundation
import Foundation
import Observation
import Speech

enum VoiceStatus: Equatable {
  case unknown, ready, missing
}

@MainActor
@Observable
final class SpeechService {
  private let synth = AVSpeechSynthesizer()
  var status: VoiceStatus = .unknown
  var isListening = false
  private var engine: AVAudioEngine?
  private var recognition: SFSpeechRecognitionTask?
  private var tapInstalled = false

  func prepare() {
    status = AVSpeechSynthesisVoice(language: "el-GR") == nil ? .missing : .ready
  }

  var canRecognize: Bool {
    SFSpeechRecognizer(locale: Locale(identifier: "el-GR")) != nil
  }

  func speak(_ text: String, slow: Bool = false) {
    let utterance = AVSpeechUtterance(string: text)
    utterance.voice = AVSpeechSynthesisVoice(language: "el-GR")
    utterance.rate = slow ? 0.36 : 0.46
    synth.stopSpeaking(at: .immediate)
    synth.speak(utterance)
  }

  func stop() {
    synth.stopSpeaking(at: .immediate)
    tearDownAudio()
  }

  func listen() async -> String? {
    guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "el-GR")), recognizer.isAvailable else {
      return nil
    }
    let speechOK = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
      SFSpeechRecognizer.requestAuthorization { status in
        continuation.resume(returning: status == .authorized)
      }
    }
    guard speechOK else { return nil }
    let micOK = await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
      AVAudioApplication.requestRecordPermission { granted in
        continuation.resume(returning: granted)
      }
    }
    guard micOK else { return nil }
    let session = AVAudioSession.sharedInstance()
    do {
      try session.setCategory(.playAndRecord, mode: .measurement, options: [.duckOthers, .defaultToSpeaker])
      try session.setActive(true, options: .notifyOthersOnDeactivation)
    } catch {
      return nil
    }
    let request = SFSpeechAudioBufferRecognitionRequest()
    request.shouldReportPartialResults = false
    let audio = AVAudioEngine()
    let input = audio.inputNode
    let format = input.outputFormat(forBus: 0)
    guard format.sampleRate > 0, format.channelCount > 0 else { return nil }
    input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
      request.append(buffer)
    }
    tapInstalled = true
    engine = audio
    audio.prepare()
    do { try audio.start() } catch {
      tearDownAudio()
      return nil
    }
    isListening = true
    let gate = ResumeOnce()
    let heard: String? = await withCheckedContinuation { continuation in
      func finish(_ value: String?) {
        gate.run { continuation.resume(returning: value) }
      }
      recognition = recognizer.recognitionTask(with: request) { result, error in
        if let result, result.isFinal {
          finish(result.bestTranscription.formattedString)
        } else if error != nil {
          finish(nil)
        }
      }
      Task { @MainActor in
        try? await Task.sleep(for: .seconds(4))
        request.endAudio()
        try? await Task.sleep(for: .milliseconds(700))
        finish(nil)
      }
    }
    tearDownAudio()
    try? session.setCategory(.playback, mode: .spokenAudio)
    try? session.setActive(true)
    return heard
  }

  private func tearDownAudio() {
    engine?.stop()
    if tapInstalled {
      engine?.inputNode.removeTap(onBus: 0)
      tapInstalled = false
    }
    recognition?.cancel()
    recognition = nil
    engine = nil
    isListening = false
  }
}

private final class ResumeOnce: @unchecked Sendable {
  private let lock = NSLock()
  private var done = false
  func run(_ body: () -> Void) {
    lock.lock()
    let shouldRun = !done
    if shouldRun { done = true }
    lock.unlock()
    if shouldRun { body() }
  }
}
