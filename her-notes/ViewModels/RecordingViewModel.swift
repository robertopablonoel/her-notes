//
//  RecordingViewModel.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import Observation

@Observable
@MainActor
final class RecordingViewModel {
    // MARK: - Published State
    var recordingState: RecordingState = .idle
    var recordingDuration: TimeInterval = 0
    var audioLevels: [Float] = []
    var hasPermission: Bool = false
    var permissionStatus: PermissionStatus = .notDetermined
    var errorMessage: String?

    // MARK: - Enums
    enum RecordingState {
        case idle
        case recording
        case paused
        case stopped
    }

    enum PermissionStatus {
        case notDetermined
        case granted
        case denied
    }

    // MARK: - Services
    // TODO: Add AudioRecordingService in Phase 2

    // MARK: - Computed Properties
    var isRecording: Bool {
        recordingState == .recording
    }

    var isPaused: Bool {
        recordingState == .paused
    }

    var canRecord: Bool {
        hasPermission && recordingState == .idle
    }

    var formattedDuration: String {
        let minutes = Int(recordingDuration) / 60
        let seconds = Int(recordingDuration) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    // MARK: - Initialization
    init() {}

    // MARK: - Permission Management
    func requestMicrophonePermission() async {
        // TODO: Implement in Phase 2
        // This will use AVAudioSession to request permissions
        permissionStatus = .granted
        hasPermission = true
    }

    func checkMicrophonePermission() {
        // TODO: Implement in Phase 2
        permissionStatus = .granted
        hasPermission = true
    }

    // MARK: - Recording Controls
    func startRecording() async {
        guard hasPermission else {
            await requestMicrophonePermission()
            return
        }

        recordingState = .recording
        recordingDuration = 0
        // TODO: Implement actual recording in Phase 2
    }

    func pauseRecording() {
        guard recordingState == .recording else { return }
        recordingState = .paused
        // TODO: Implement actual pause in Phase 2
    }

    func resumeRecording() {
        guard recordingState == .paused else { return }
        recordingState = .recording
        // TODO: Implement actual resume in Phase 2
    }

    func stopRecording() async -> URL? {
        guard recordingState == .recording || recordingState == .paused else {
            return nil
        }

        recordingState = .stopped
        // TODO: Implement actual stop and return audio file URL in Phase 2

        // For now, return nil
        return nil
    }

    func cancelRecording() {
        recordingState = .idle
        recordingDuration = 0
        audioLevels = []
        // TODO: Delete recording file in Phase 2
    }

    // MARK: - Helper Methods
    func reset() {
        recordingState = .idle
        recordingDuration = 0
        audioLevels = []
        errorMessage = nil
    }
}
