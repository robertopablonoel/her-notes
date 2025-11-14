//
//  ProcessingViewModel.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import Observation

@Observable
@MainActor
final class ProcessingViewModel {
    // MARK: - Published State
    var minute: Minute
    var currentStep: ProcessingStep = .uploading
    var progress: Double = 0.0
    var statusMessage: String = "Uploading audio..."
    var isProcessing: Bool = true
    var errorMessage: String?

    // MARK: - Enums
    enum ProcessingStep: Int, CaseIterable, Identifiable {
        case uploading = 0
        case transcribing = 1
        case analyzing = 2
        case generatingNotes = 3
        case completed = 4

        var id: Int { rawValue }

        var title: String {
            switch self {
            case .uploading: return "Uploading"
            case .transcribing: return "Transcribing"
            case .analyzing: return "Analyzing"
            case .generatingNotes: return "Generating Notes"
            case .completed: return "Completed"
            }
        }

        var icon: String {
            switch self {
            case .uploading: return "arrow.up.circle.fill"
            case .transcribing: return "waveform.circle.fill"
            case .analyzing: return "brain.head.profile"
            case .generatingNotes: return "doc.text.fill"
            case .completed: return "checkmark.circle.fill"
            }
        }

        var progressRange: ClosedRange<Double> {
            switch self {
            case .uploading: return 0...0.1
            case .transcribing: return 0.1...0.6
            case .analyzing: return 0.6...0.8
            case .generatingNotes: return 0.8...0.95
            case .completed: return 0.95...1.0
            }
        }
    }

    // MARK: - Services
    private let storageService: StorageService
    // TODO: Add TranscriptionService and AIService in Phase 4

    // MARK: - Computed Properties
    var progressPercentage: Int {
        Int(progress * 100)
    }

    var isComplete: Bool {
        currentStep == .completed && progress >= 1.0
    }

    var steps: [ProcessingStep] {
        ProcessingStep.allCases
    }

    // MARK: - Initialization
    init(minute: Minute, storageService: StorageService = .shared) {
        self.minute = minute
        self.storageService = storageService
    }

    // MARK: - Processing Pipeline
    func startProcessing(audioFileURL: URL) async {
        isProcessing = true
        errorMessage = nil

        do {
            // Step 1: Upload audio
            await updateProgress(step: .uploading, message: "Uploading audio file...")
            try await uploadAudio(audioFileURL)

            // Step 2: Transcribe
            await updateProgress(step: .transcribing, message: "Transcribing audio...")
            try await transcribeAudio()

            // Step 3: Analyze
            await updateProgress(step: .analyzing, message: "Analyzing content...")
            try await analyzeContent()

            // Step 4: Generate notes
            await updateProgress(step: .generatingNotes, message: "Generating meeting notes...")
            try await generateNotes()

            // Step 5: Complete
            await updateProgress(step: .completed, message: "Processing complete!")
            minute.status = .completed
            try storageService.updateMinute(minute)

        } catch {
            errorMessage = "Processing failed: \(error.localizedDescription)"
            minute.status = .failed
            try? storageService.updateMinute(minute)
            isProcessing = false
        }
    }

    // MARK: - Processing Steps (Placeholders)
    private func uploadAudio(_ url: URL) async throws {
        // TODO: Implement in Phase 3
        // Simulate upload
        try await Task.sleep(for: .seconds(1))
        progress = 0.1
    }

    private func transcribeAudio() async throws {
        // TODO: Implement in Phase 4 with TranscriptionService
        // Simulate transcription with progress updates
        for i in 1...10 {
            try await Task.sleep(for: .milliseconds(300))
            progress = 0.1 + (0.05 * Double(i))
        }
    }

    private func analyzeContent() async throws {
        // TODO: Implement in Phase 4
        // Simulate analysis
        try await Task.sleep(for: .seconds(1))
        progress = 0.8
    }

    private func generateNotes() async throws {
        // TODO: Implement in Phase 4 with AIService
        // Simulate notes generation
        try await Task.sleep(for: .seconds(2))
        progress = 0.95
    }

    // MARK: - Helper Methods
    private func updateProgress(step: ProcessingStep, message: String) async {
        currentStep = step
        statusMessage = message
        progress = step.progressRange.lowerBound

        // Update minute processing progress
        minute.processingProgress = ProcessingProgress(
            currentStep: step.rawValue,
            totalSteps: ProcessingStep.allCases.count,
            percentage: progress,
            stepName: step.title
        )

        try? storageService.updateMinute(minute)
    }

    func retry() async {
        guard let audioUrl = minute.audioUrl else { return }
        await startProcessing(audioFileURL: audioUrl)
    }

    func cancel() {
        isProcessing = false
        minute.status = .failed
        try? storageService.updateMinute(minute)
    }
}
