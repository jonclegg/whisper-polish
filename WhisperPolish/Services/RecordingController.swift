import Foundation
import Observation

/// App-wide recording state behind the persistent dock. Recording is no
/// longer a modal screen — the dock expands into a pill wherever you are,
/// so this controller outlives any single view.
@MainActor
@Observable
final class RecordingController {
    enum Phase: Equatable {
        case idle
        case starting
        case recording
    }

    private(set) var phase: Phase = .idle
    var errorMessage: String?
    /// The recording was started from the keyboard, so its transcript goes back there.
    private(set) var isKeyboardDictation = false

    let recorder = AudioRecorder()

    var isActive: Bool { phase != .idle }

    /// When "Record on open" started the current recording; nil for any other.
    private var launchRecordingStartedAt: Date?

    /// How long after "Record on open" starts a recording the keyboard may
    /// still claim it. The two calls race within the same activation, so a
    /// few seconds is plenty, and anything older holds speech from before the
    /// keyboard asked, which must never be typed into another app.
    static let keyboardClaimWindow: TimeInterval = 5

    /// "Record on open" and the keyboard's record button both start a
    /// recording when the keyboard opens the app, in no fixed order. If the
    /// launch one got there first, the keyboard may take it over; any other
    /// recording already in progress stays the app's own.
    nonisolated static func keyboardMayClaim(launchRecordingStartedAt: Date?, now: Date) -> Bool {
        guard let launchRecordingStartedAt else { return false }
        return now.timeIntervalSince(launchRecordingStartedAt) < keyboardClaimWindow
    }

    func begin(forKeyboard: Bool = false, onLaunch: Bool = false) async {
        guard phase == .idle else {
            if forKeyboard, Self.keyboardMayClaim(launchRecordingStartedAt: launchRecordingStartedAt, now: .now) {
                isKeyboardDictation = true
                PolishLog.write("dictation keyboard claimed the record-on-open recording")
            } else {
                PolishLog.write("dictation begin ignored: already \(phase) forKeyboard=\(forKeyboard) onLaunch=\(onLaunch)")
            }
            return
        }
        PolishLog.write("dictation begin forKeyboard=\(forKeyboard) onLaunch=\(onLaunch)")
        launchRecordingStartedAt = onLaunch ? .now : nil
        phase = .starting
        isKeyboardDictation = forKeyboard
        guard await AudioRecorder.requestPermission() else {
            phase = .idle
            errorMessage = "Microphone access is off. Enable it in Settings → Privacy → Microphone."
            PolishLog.write("dictation begin failed: no microphone permission")
            return
        }
        do {
            try await recorder.start()
            phase = .recording
            PolishLog.write("dictation recording")
        } catch {
            phase = .idle
            errorMessage = error.localizedDescription
            PolishLog.write("dictation begin failed: \(error)")
        }
    }

    func stop() -> (url: URL, duration: TimeInterval)? {
        guard isActive else { return nil }
        phase = .idle
        return recorder.stop()
    }

    func cancel() {
        guard isActive else { return }
        phase = .idle
        recorder.cancel()
    }
}
