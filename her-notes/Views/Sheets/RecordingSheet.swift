//
//  RecordingSheet.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct RecordingSheet: View {
    @State private var viewModel = RecordingViewModel()
    @State private var showingSaveDialog = false
    @State private var recordingTitle = ""
    @Environment(\.dismiss) var dismiss
    @ObservedObject var themeManager = ThemeManager.shared

    let onComplete: (URL, String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Spacer()

                Text("Minutes AI")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.textPrimary)

                Spacer()

                Button(action: {
                    Task {
                        await viewModel.cancelRecording()
                        dismiss()
                    }
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.textSecondary)
                        .font(.system(size: 18, weight: .medium))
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
                        showingSaveDialog = true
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
        .alert("Save Recording", isPresented: $showingSaveDialog) {
            TextField("Recording title", text: $recordingTitle)
            Button("Cancel", role: .cancel) {
                recordingTitle = ""
            }
            Button("Save") {
                if let url = viewModel.recordingURL {
                    let title = recordingTitle.isEmpty ? "Recording \(Date().formatted(date: .abbreviated, time: .shortened))" : recordingTitle
                    onComplete(url, title)
                    dismiss()
                }
            }
        } message: {
            Text("Enter a title for this recording")
        }
        .task {
            // Auto-start recording if we have permission
            if viewModel.hasPermission && viewModel.recordingState == .idle {
                await viewModel.startRecording()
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
}

#Preview {
    RecordingSheet { url, title in
        print("Recording saved: \(title) at \(url)")
    }
}
