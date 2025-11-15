//
//  AudioRecordingService.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import AVFoundation

/// Service responsible for audio recording using AVFoundation
@MainActor
final class AudioRecordingService: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var isRecording = false
    @Published var isPaused = false
    @Published var currentDuration: TimeInterval = 0
    @Published var averagePower: Float = 0
    @Published var peakPower: Float = 0
    @Published var permissionStatus: PermissionStatus = .notDetermined

    // MARK: - Private Properties
    private var audioRecorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    private var recordingStartTime: Date?
    private var pausedDuration: TimeInterval = 0
    private var lastPauseTime: Date?

    // MARK: - Enums
    enum PermissionStatus {
        case notDetermined
        case granted
        case denied
    }

    enum RecordingError: LocalizedError {
        case permissionDenied
        case recordingFailed(String)
        case noActiveRecording
        case fileSystemError

        var errorDescription: String? {
            switch self {
            case .permissionDenied:
                return "Microphone permission denied. Please enable in Settings."
            case .recordingFailed(let message):
                return "Recording failed: \(message)"
            case .noActiveRecording:
                return "No active recording to stop"
            case .fileSystemError:
                return "Failed to access file system"
            }
        }
    }

    // MARK: - Initialization
    override init() {
        super.init()
        checkPermissionStatus()
    }

    // MARK: - Permission Management
    func checkPermissionStatus() {
        switch AVAudioSession.sharedInstance().recordPermission {
        case .granted:
            permissionStatus = .granted
        case .denied:
            permissionStatus = .denied
        case .undetermined:
            permissionStatus = .notDetermined
        @unknown default:
            permissionStatus = .notDetermined
        }
    }

    func requestPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                Task { @MainActor in
                    self.permissionStatus = granted ? .granted : .denied
                    continuation.resume(returning: granted)
                }
            }
        }
    }

    // MARK: - Recording Control
    func startRecording() async throws -> URL {
        // Check permission
        if permissionStatus != .granted {
            let granted = await requestPermission()
            guard granted else {
                throw RecordingError.permissionDenied
            }
        }

        // Configure audio session
        try configureAudioSession()

        // Create recording URL
        let recordingURL = try createRecordingURL()

        // Configure recorder
        let settings = getRecordingSettings()
        audioRecorder = try AVAudioRecorder(url: recordingURL, settings: settings)
        audioRecorder?.delegate = self
        audioRecorder?.isMeteringEnabled = true
        audioRecorder?.prepareToRecord()

        // Start recording
        guard audioRecorder?.record() == true else {
            throw RecordingError.recordingFailed("Failed to start recording")
        }

        // Update state
        isRecording = true
        isPaused = false
        recordingStartTime = Date()
        pausedDuration = 0

        // Start monitoring
        startMonitoring()

        return recordingURL
    }

    func pauseRecording() throws {
        guard isRecording, !isPaused else {
            throw RecordingError.noActiveRecording
        }

        audioRecorder?.pause()
        isPaused = true
        lastPauseTime = Date()

        // Stop the timer when paused
        recordingTimer?.invalidate()
        recordingTimer = nil
    }

    func resumeRecording() throws {
        guard isRecording, isPaused else {
            throw RecordingError.noActiveRecording
        }

        // Calculate paused duration
        if let lastPause = lastPauseTime {
            pausedDuration += Date().timeIntervalSince(lastPause)
        }

        audioRecorder?.record()
        isPaused = false

        // Restart the timer
        startMonitoring()
    }

    func stopRecording() async throws -> URL {
        guard isRecording else {
            throw RecordingError.noActiveRecording
        }

        // Stop timer
        recordingTimer?.invalidate()
        recordingTimer = nil

        // Stop recording
        audioRecorder?.stop()

        // Get URL before cleaning up
        guard let recordingURL = audioRecorder?.url else {
            throw RecordingError.fileSystemError
        }

        // Cleanup
        isRecording = false
        isPaused = false
        currentDuration = 0
        averagePower = 0
        peakPower = 0
        recordingStartTime = nil
        pausedDuration = 0

        // Deactivate audio session
        try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

        return recordingURL
    }

    func cancelRecording() async throws {
        guard isRecording else { return }

        let recordingURL = audioRecorder?.url

        // Stop recording
        recordingTimer?.invalidate()
        recordingTimer = nil
        audioRecorder?.stop()
        audioRecorder = nil

        // Delete file
        if let url = recordingURL, FileManager.default.fileExists(atPath: url.path) {
            try? FileManager.default.removeItem(at: url)
        }

        // Reset state
        isRecording = false
        isPaused = false
        currentDuration = 0
        averagePower = 0
        peakPower = 0
        recordingStartTime = nil
        pausedDuration = 0

        // Deactivate audio session
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    // MARK: - Private Methods
    private func configureAudioSession() throws {
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetooth])
        try session.setActive(true)
    }

    private func createRecordingURL() throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioDirectory = documentsPath.appendingPathComponent(Config.Storage.audioDirectory, isDirectory: true)

        // Create directory if needed
        if !FileManager.default.fileExists(atPath: audioDirectory.path) {
            try FileManager.default.createDirectory(at: audioDirectory, withIntermediateDirectories: true)
        }

        // Generate unique filename
        let timestamp = ISO8601DateFormatter().string(from: Date())
        let filename = "recording_\(timestamp).m4a"
        return audioDirectory.appendingPathComponent(filename)
    }

    private func getRecordingSettings() -> [String: Any] {
        let quality = Config.Audio.quality

        return [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: quality.sampleRate,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
            AVEncoderBitRateKey: quality.bitRate
        ]
    }

    private func startMonitoring() {
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                guard let self = self else { return }
                self.updateMeters()
            }
        }
    }

    private func updateMeters() {
        guard let recorder = audioRecorder, recorder.isRecording else { return }

        recorder.updateMeters()

        // Update power levels
        averagePower = recorder.averagePower(forChannel: 0)
        peakPower = recorder.peakPower(forChannel: 0)

        // Update duration (timer only runs when recording, not paused)
        if let startTime = recordingStartTime {
            currentDuration = Date().timeIntervalSince(startTime) - pausedDuration
        }
    }

    // MARK: - Utility Methods
    func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    func normalizedPowerLevel() -> CGFloat {
        // Convert dB (-160 to 0) to normalized value (0 to 1)
        let minDb: Float = -80
        let maxDb: Float = 0

        let clampedPower = max(minDb, min(maxDb, averagePower))
        return CGFloat((clampedPower - minDb) / (maxDb - minDb))
    }
}

// MARK: - AVAudioRecorderDelegate
extension AudioRecordingService: AVAudioRecorderDelegate {
    nonisolated func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        Task { @MainActor in
            if !flag {
                print("Recording did not finish successfully")
            }
        }
    }

    nonisolated func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        Task { @MainActor in
            if let error = error {
                print("Recording encode error: \(error.localizedDescription)")
            }
        }
    }
}
