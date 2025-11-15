//
//  RecordingSheet.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct RecordingSheet: View {
    @State private var viewModel = RecordingViewModel()
    @Environment(\.dismiss) var dismiss
    @ObservedObject var themeManager = ThemeManager.shared
    @State private var showCancelConfirmation = false

    let onComplete: (URL, String, TimeInterval) -> Void

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Header
                HStack {
                    Text("Record Audio")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.textPrimary)

                    Spacer()

                    Button(action: {
                        // Show confirmation if currently recording or paused
                        if viewModel.recordingState == .recording || viewModel.recordingState == .paused || viewModel.recordingState == .stopped {
                            showCancelConfirmation = true
                        } else {
                            Task {
                                await viewModel.cancelRecording()
                                dismiss()
                            }
                        }
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.textSecondary)
                            .font(.system(size: 24))
                    }
                }
                .padding(Spacing.md)

            Spacer()

            // Permission Request (if needed)
            if !viewModel.hasPermission && viewModel.recordingState == .idle {
                VStack(spacing: Spacing.lg) {
                    Image(systemName: "mic.slash.fill")
                        .font(.system(size: 80))
                        .foregroundColor(.textSecondary)

                    Text("Microphone Access Required")
                        .font(Typography.h3)
                        .foregroundColor(.textPrimary)

                    Text("We need access to your microphone to record audio")
                        .font(Typography.body)
                        .foregroundColor(.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.xl)

                    Button(action: {
                        Task {
                            await viewModel.requestMicrophonePermission()
                        }
                    }) {
                        Text("Grant Permission")
                            .font(Typography.body)
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.md)
                            .background(Color.primary)
                            .cornerRadius(BorderRadius.md)
                    }
                    .padding(.horizontal, Spacing.xl)
                }
            } else {
                // Recording Interface
                VStack(spacing: Spacing.xl) {
                    // Large Microphone Button
                    Button(action: {
                        handleCircleTap()
                    }) {
                        ZStack {
                            if viewModel.isRecording {
                                // Filled circle when recording
                                Circle()
                                    .fill(Color.primary)
                                    .frame(width: 240, height: 240)
                            } else {
                                // Outlined circle when paused
                                Circle()
                                    .strokeBorder(Color.primary, lineWidth: 3)
                                    .background(Circle().fill(Color.background))
                                    .frame(width: 240, height: 240)
                            }

                            Image(systemName: "mic.fill")
                                .font(.system(size: 80))
                                .foregroundColor(viewModel.isRecording ? .white : .primary)
                        }
                    }
                    .disabled(!viewModel.hasPermission)

                    // Duration
                    Text(viewModel.formattedDuration)
                        .font(.system(size: 48, weight: .light))
                        .foregroundColor(.textPrimary)
                        .monospacedDigit()

                    // Three dots indicator
                    HStack(spacing: 8) {
                        ForEach(0..<3) { _ in
                            Circle()
                                .fill(Color.primary)
                                .frame(width: 8, height: 8)
                        }
                    }
                    .opacity(viewModel.isRecording ? 1 : 0.3)

                    // Status Text
                    Text(statusText)
                        .font(.system(size: 17))
                        .foregroundColor(.textSecondary)
                }
            }

            Spacer()

            // Bottom Section
            VStack(spacing: Spacing.lg) {
                // Save Button (only when paused/stopped)
                if viewModel.recordingState == .paused || viewModel.recordingState == .stopped {
                    Button(action: {
                        handleSave()
                    }) {
                        Text("Transcribe & Summarize")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, Spacing.md)
                            .background(Color.primary)
                            .cornerRadius(BorderRadius.pill)
                    }
                    .padding(.horizontal, Spacing.md)
                }

                // Error Message
                if let error = viewModel.errorMessage {
                    Text(error)
                        .font(Typography.caption)
                        .foregroundColor(.error)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.xl)
                }
            }
            .padding(.bottom, Spacing.xl)
        }
        .background(Color.background)
        .navigationBarHidden(true)
        .confirmationDialog(
            "Discard Recording?",
            isPresented: $showCancelConfirmation,
            titleVisibility: .visible
        ) {
            Button("Discard Recording", role: .destructive) {
                Task {
                    await viewModel.cancelRecording()
                    dismiss()
                }
            }
            Button("Continue Recording", role: .cancel) {}
        } message: {
            Text("Are you sure you want to discard this recording? This action cannot be undone.")
        }
        .task {
            // Auto-start recording if we have permission
            if viewModel.hasPermission && viewModel.recordingState == .idle {
                await viewModel.startRecording()
            }
        }
        }
    }

    // MARK: - Helper Properties
    private var statusText: String {
        switch viewModel.recordingState {
        case .idle:
            return "Ready to record"
        case .recording:
            return "Tap to stop recording..."
        case .paused, .stopped:
            return "Recording paused"
        }
    }

    // MARK: - Actions
    private func handleCircleTap() {
        if viewModel.isRecording {
            // Pause recording
            viewModel.pauseRecording()
        } else if viewModel.isPaused || viewModel.recordingState == .stopped {
            // Resume recording
            viewModel.resumeRecording()
        } else {
            // Should not reach here as auto-start handles initial recording
            Task {
                await viewModel.startRecording()
            }
        }
    }

    private func handleSave() {
        print("🟠 RecordingSheet handleSave called")

        Task {
            // Stop the recording first to finalize the file
            print("🟠 Stopping recording to finalize file...")
            guard let url = await viewModel.stopRecording() else {
                print("🔴 ERROR: Failed to stop recording!")
                return
            }

            print("🟠 Recording URL: \(url)")

            let duration = viewModel.recordingDuration
            print("🟠 Recording duration: \(duration) seconds (\(Int(duration) / 60) min, \(Int(duration) % 60) sec)")

            // Auto-generate title with current date/time
            let formatter = DateFormatter()
            formatter.dateStyle = .medium
            formatter.timeStyle = .short
            let title = "Recording \(formatter.string(from: Date()))"

            print("🟠 Generated title: \(title)")
            print("🟠 Calling onComplete callback...")

            // Call completion on main thread and ensure it completes before dismissing
            await MainActor.run {
                onComplete(url, title, duration)
            }

            // Small delay to ensure ProcessingView is set up before dismissing
            try? await Task.sleep(for: .milliseconds(100))

            print("🟠 Dismissing RecordingSheet...")
            dismiss()
        }
    }
}

#Preview {
    RecordingSheet { url, title, duration in
        print("Recording saved: \(title) at \(url) with duration \(duration)s")
    }
}
