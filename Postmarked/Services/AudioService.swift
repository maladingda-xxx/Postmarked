import AVFoundation
import Combine
import Foundation

enum LetterAudioFiles {
    static func url(for path: String) -> URL? {
        guard !path.isEmpty else { return nil }
        let name = (path as NSString).lastPathComponent
        guard name != ".", name != "..", (name as NSString).pathExtension.lowercased() == "m4a" else {
            return nil
        }
        return URL.documentsDirectory.appendingPathComponent(name, isDirectory: false)
    }

    static func remove(_ path: String) {
        guard let url = url(for: path) else { return }
        do {
            try FileManager.default.removeItem(at: url)
        } catch CocoaError.fileNoSuchFile {
            // An already removed file needs no cleanup.
        } catch {
            // The letter has already been removed from the mailbox.
            NSLog("Postmarked could not remove a recording (%@).", String(describing: type(of: error)))
        }
    }
}

final class AudioService: NSObject, ObservableObject, AVAudioRecorderDelegate, AVAudioPlayerDelegate {
    @Published private(set) var isRecording = false
    @Published private(set) var isPlaying = false
    @Published private(set) var isRequestingRecording = false
    @Published private(set) var recordingDuration: TimeInterval = 0
    @Published var errorMessage: String?

    private var recorder: AVAudioRecorder?
    private var player: AVAudioPlayer?
    private var timer: Timer?
    private var recordingRequest: Task<Void, Never>?
    private var interruptionObserver: AnyCancellable?

    override init() {
        super.init()
        interruptionObserver = NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] notification in
                let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                guard type == AVAudioSession.InterruptionType.began.rawValue else { return }
                self?.cancelRecording(reportFailure: true)
                self?.stopPlayback()
            }
    }

    func requestRecording() {
        guard !isRequestingRecording, !isRecording else { return }
        isRequestingRecording = true
        recordingRequest = Task {
            defer {
                isRequestingRecording = false
                recordingRequest = nil
            }
            let allowed = await AVAudioApplication.requestRecordPermission()
            guard !Task.isCancelled else { return }
            guard allowed else {
                errorMessage = "Allow microphone access in Settings to record a voice message."
                return
            }
            beginRecording()
        }
    }

    private func beginRecording() {
        let name = UUID().uuidString + ".m4a"
        guard let url = LetterAudioFiles.url(for: name) else { return }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            let recorder = try AVAudioRecorder(url: url, settings: [
                AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
                AVSampleRateKey: 44100,
                AVNumberOfChannelsKey: 1
            ])
            recorder.delegate = self
            guard recorder.record() else {
                throw AudioFailure.couldNotStart
            }
            self.recorder = recorder
            recordingDuration = 0
            isRecording = true
            timer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { [weak self] _ in
                MainActor.assumeIsolated {
                    self?.recordingDuration = self?.recorder?.currentTime ?? 0
                }
            }
        } catch {
            LetterAudioFiles.remove(name)
            deactivateSession()
            errorMessage = "Recording could not start. Try again."
        }
    }

    func finishRecording() -> String? {
        guard let recorder else { return nil }
        let url = recorder.url
        endRecording()
        guard let audio = try? AVAudioFile(forReading: url), audio.length > 0 else {
            LetterAudioFiles.remove(url.lastPathComponent)
            errorMessage = "The recording could not be saved. Try again."
            return nil
        }
        return url.lastPathComponent
    }

    func cancelRecording(reportFailure: Bool = false) {
        guard let recorder else { return }
        let name = recorder.url.lastPathComponent
        endRecording()
        LetterAudioFiles.remove(name)
        if reportFailure {
            errorMessage = "Recording was interrupted. Record the message again."
        }
    }

    func cancelRecordingRequest() {
        recordingRequest?.cancel()
    }

    private func endRecording() {
        let recorder = self.recorder
        self.recorder = nil
        recorder?.delegate = nil
        recorder?.stop()
        timer?.invalidate()
        timer = nil
        isRecording = false
        deactivateSession()
    }

    func startPlayback(path: String) {
        guard let url = LetterAudioFiles.url(for: path) else {
            errorMessage = String(localized: "This recording is unavailable.")
            return
        }
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
            let player = try AVAudioPlayer(contentsOf: url)
            player.delegate = self
            guard player.play() else {
                throw AudioFailure.couldNotStart
            }
            self.player = player
            isPlaying = true
        } catch {
            deactivateSession()
            errorMessage = String(localized: "This recording could not be played.")
        }
    }

    func stopPlayback() {
        guard let player else { return }
        self.player = nil
        player.delegate = nil
        player.stop()
        isPlaying = false
        deactivateSession()
    }

    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        guard recorder === self.recorder else { return }
        cancelRecording(reportFailure: true)
    }

    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        guard recorder === self.recorder else { return }
        cancelRecording(reportFailure: true)
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        guard player === self.player else { return }
        stopPlayback()
        if !flag {
            errorMessage = String(localized: "This recording could not be played.")
        }
    }

    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        guard player === self.player else { return }
        stopPlayback()
        errorMessage = String(localized: "This recording could not be played.")
    }

    private func deactivateSession() {
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    private enum AudioFailure: Error {
        case couldNotStart
    }
}
