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
    private let transcriptionService = TranscriptionService.shared
    private let summarizationService = SummarizationService.shared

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
        print("🔵 ProcessingViewModel startProcessing called")
        print("🔵 Audio file URL: \(audioFileURL)")
        isProcessing = true
        errorMessage = nil

        do {
            // Step 1: Upload audio
            print("🔵 Step 1: Upload audio")
            await updateProgress(step: .uploading, message: "Uploading audio file...")
            try await uploadAudio(audioFileURL)
            print("🔵 Upload complete")

            // Step 2: Transcribe
            print("🔵 Step 2: Transcribe audio")
            await updateProgress(step: .transcribing, message: "Transcribing audio...")
            try await transcribeAudio()
            print("🔵 Transcription complete")

            // Step 3: Analyze
            print("🔵 Step 3: Analyze content")
            await updateProgress(step: .analyzing, message: "Analyzing content...")
            try await analyzeContent()
            print("🔵 Analysis complete")

            // Step 4: Generate notes
            print("🔵 Step 4: Generate notes")
            await updateProgress(step: .generatingNotes, message: "Generating meeting notes...")
            try await generateNotes()
            print("🔵 Note generation complete")

            // Step 5: Complete
            print("🔵 Step 5: Complete")
            await updateProgress(step: .completed, message: "Processing complete!")
            progress = 1.0  // Set to 100% for completion
            minute.status = .completed
            try storageService.updateMinute(minute)
            print("🔵 All processing complete!")

        } catch {
            print("🔴 Processing error: \(error)")
            print("🔴 Error details: \(error.localizedDescription)")
            errorMessage = "Processing failed: \(error.localizedDescription)"
            minute.status = .failed
            try? storageService.updateMinute(minute)
            isProcessing = false
        }
    }

    // MARK: - Processing Steps
    private func uploadAudio(_ url: URL) async throws {
        // Audio file is already saved locally, so we just need to store the URL
        minute.audioUrl = url
        try storageService.updateMinute(minute)

        // Small delay to show the step
        try await Task.sleep(for: .milliseconds(500))
        progress = 0.1
    }

    private func transcribeAudio() async throws {
        guard let audioUrl = minute.audioUrl else {
            print("🔴 No audio URL found!")
            throw NSError(domain: "ProcessingViewModel", code: -1, userInfo: [
                NSLocalizedDescriptionKey: "Audio URL not found"
            ])
        }

        print("🔵 Calling TranscriptionService with URL: \(audioUrl)")

        // Transcribe audio with progress updates
        let transcript = try await transcriptionService.transcribeWithProgress(audioURL: audioUrl) { transcriptionProgress in
            Task { @MainActor in
                // Map transcription progress to overall progress (0.1 to 0.6)
                let progressRange = ProcessingStep.transcribing.progressRange
                self.progress = progressRange.lowerBound + (transcriptionProgress * (progressRange.upperBound - progressRange.lowerBound))
                print("🔵 Transcription progress: \(Int(transcriptionProgress * 100))%")
            }
        }

        print("🔵 Got transcript with \(transcript.entries.count) entries")

        // Save transcript to minute
        minute.transcript = transcript
        try storageService.updateMinute(minute)

        progress = 0.6
    }

    private func analyzeContent() async throws {
        // This step is combined with note generation
        // Just a placeholder to show progress
        try await Task.sleep(for: .milliseconds(500))
        progress = 0.8
    }

    private func generateNotes() async throws {
        guard let transcript = minute.transcript else {
            throw NSError(domain: "ProcessingViewModel", code: -2, userInfo: [
                NSLocalizedDescriptionKey: "Transcript not found"
            ])
        }

        // Generate structured notes from transcript
        let notes = try await summarizationService.summarizeWithProgress(transcript: transcript) { summarizationProgress in
            Task { @MainActor in
                // Map summarization progress to overall progress (0.8 to 0.95)
                let progressRange = ProcessingStep.generatingNotes.progressRange
                self.progress = progressRange.lowerBound + (summarizationProgress * (progressRange.upperBound - progressRange.lowerBound))
            }
        }

        // Save notes to minute
        minute.notes = notes
        try storageService.updateMinute(minute)

        progress = 0.95
    }

    // MARK: - Helper Methods
    private func updateProgress(step: ProcessingStep, message: String) async {
        currentStep = step
        statusMessage = message
        progress = step.progressRange.lowerBound

        // Update minute processing progress (but don't save to DB during processing)
        minute.processingProgress = ProcessingProgress(
            currentStep: step.rawValue,
            totalSteps: ProcessingStep.allCases.count,
            percentage: progress,
            stepName: step.title
        )

        // Note: We don't save to SwiftData here to avoid triggering view re-renders
        // The minute will be saved at major checkpoints (after transcription, after notes, etc.)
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
