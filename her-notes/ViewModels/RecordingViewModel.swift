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
    var averagePower: Float = 0
    var peakPower: Float = 0
    var recordingURL: URL?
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
    private let audioService: AudioRecordingService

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
    init() {
        self.audioService = AudioRecordingService()
        updatePermissionStatus()
    }

    // MARK: - Permission Management
    func updatePermissionStatus() {
        audioService.checkPermissionStatus()
        switch audioService.permissionStatus {
        case .granted:
            permissionStatus = .granted
            hasPermission = true
        case .denied:
            permissionStatus = .denied
            hasPermission = false
        case .notDetermined:
            permissionStatus = .notDetermined
            hasPermission = false
        }
    }

    func requestMicrophonePermission() async {
        let granted = await audioService.requestPermission()
        permissionStatus = granted ? .granted : .denied
        hasPermission = granted
    }

    func checkMicrophonePermission() {
        updatePermissionStatus()
    }

    // MARK: - Recording Controls
    func startRecording() async {
        if !hasPermission {
            await requestMicrophonePermission()
            guard hasPermission else { return }
        }

        do {
            let url = try await audioService.startRecording()
            recordingURL = url
            recordingState = .recording
            recordingDuration = 0
            errorMessage = nil

            // Start observing audio service state
            startObserving()
        } catch {
            errorMessage = error.localizedDescription
            print("Failed to start recording: \(error)")
        }
    }

    func pauseRecording() {
        guard recordingState == .recording else { return }

        do {
            try audioService.pauseRecording()
            recordingState = .paused
        } catch {
            errorMessage = error.localizedDescription
            print("Failed to pause recording: \(error)")
        }
    }

    func resumeRecording() {
        guard recordingState == .paused else { return }

        do {
            try audioService.resumeRecording()
            recordingState = .recording
            // Restart observing the audio service
            startObserving()
        } catch {
            errorMessage = error.localizedDescription
            print("Failed to resume recording: \(error)")
        }
    }

    func stopRecording() async -> URL? {
        guard recordingState == .recording || recordingState == .paused else {
            return nil
        }

        do {
            let url = try await audioService.stopRecording()
            recordingState = .stopped
            stopObserving()
            return url
        } catch {
            errorMessage = error.localizedDescription
            print("Failed to stop recording: \(error)")
            return nil
        }
    }

    func cancelRecording() async {
        do {
            try await audioService.cancelRecording()
            recordingState = .idle
            recordingDuration = 0
            recordingURL = nil
            averagePower = 0
            peakPower = 0
            errorMessage = nil
            stopObserving()
        } catch {
            errorMessage = error.localizedDescription
            print("Failed to cancel recording: \(error)")
        }
    }

    // MARK: - Private Methods
    private func startObserving() {
        // Observe audio service properties
        Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] timer in
            Task { @MainActor [weak self] in
                guard let self = self, self.recordingState == .recording else {
                    timer.invalidate()
                    return
                }

                self.recordingDuration = self.audioService.currentDuration
                self.averagePower = self.audioService.averagePower
                self.peakPower = self.audioService.peakPower
            }
        }
    }

    private func stopObserving() {
        // Timer will invalidate itself when recordingState changes
    }

    // MARK: - Helper Methods
    func reset() {
        recordingState = .idle
        recordingDuration = 0
        recordingURL = nil
        averagePower = 0
        peakPower = 0
        errorMessage = nil
    }
}
