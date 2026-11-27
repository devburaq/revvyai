import Foundation
import AVFoundation

/// 10-second m4a recorder tuned for machine noise:
/// .measurement mode disables Apple's voice processing / AGC so the engine
/// sound arrives unflattened. Publishes a level for the waveform UI.
@MainActor
final class RecorderService: NSObject, ObservableObject {
    enum State: Equatable { case idle, recording(secondsLeft: Int), done(URL), denied, failed(String) }

    @Published private(set) var state: State = .idle
    @Published private(set) var level: Float = 0 // 0..1 for UI bars

    static let duration = 10
    private var recorder: AVAudioRecorder?
    private var ticker: Timer?

    func requestPermissionAndRecord() {
        AVAudioApplication.requestRecordPermission { [weak self] granted in
            Task { @MainActor in
                guard let self else { return }
                granted ? self.start() : (self.state = .denied)
            }
        }
    }

    private func start() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .measurement, options: [.defaultToSpeaker])
            try session.setActive(true)

            let url = FileManager.default.temporaryDirectory
                .appendingPathComponent("noise_\(Int(Date().timeIntervalSince1970)).m4a")
            let settings: [String: Any] = [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44_100,
                AVNumberOfChannelsKey: 1,
                AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            ]
            let rec = try AVAudioRecorder(url: url, settings: settings)
            rec.isMeteringEnabled = true
            rec.record(forDuration: TimeInterval(Self.duration))
            recorder = rec
            state = .recording(secondsLeft: Self.duration)

            var remaining = Self.duration
            ticker?.invalidate()
            let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
                Task { @MainActor in
                    guard let self, let rec = self.recorder else { return }
                    rec.updateMeters()
                    // -60dB..0dB -> 0..1
                    let db = rec.averagePower(forChannel: 0)
                    self.level = max(0, min(1, (db + 60) / 60))
                    let elapsed = rec.currentTime
                    let left = Self.duration - Int(elapsed)
                    if left != remaining { remaining = left; self.state = .recording(secondsLeft: max(0, left)) }
                    if !rec.isRecording {
                        self.finish(url: rec.url)
                    }
                }
            }
            RunLoop.main.add(timer, forMode: .common)
            ticker = timer
        } catch {
            state = .failed(error.localizedDescription)
        }
    }

    func cancel() {
        recorder?.stop()
        recorder = nil
        ticker?.invalidate()
        state = .idle
        level = 0
    }

    private func finish(url: URL) {
        ticker?.invalidate()
        recorder = nil
        level = 0
        state = .done(url)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }
}
