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
                Text("Recording")
                    .font(Typography.h3)
                    .foregroundColor(.textPrimary)

                Spacer()

                if viewModel.recordingState != .idle {
                    Button(action: {
                        Task {
                            await viewModel.cancelRecording()
                            dismiss()
                        }
                    }) {
                        Text("Cancel")
                            .font(.system(size: 16))
                            .foregroundColor(.error)
                    }
                }

                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textSecondary)
                        .font(.system(size: 24))
                }
            }
            .padding(Spacing.md)
            .background(Color.background)
            .overlay(
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundColor(.border),
                alignment: .bottom
            )

            Spacer()

            // Recording Status
            VStack(spacing: Spacing.xl) {
                // Waveform Visualization
                WaveformView(
                    averagePower: viewModel.averagePower,
                    peakPower: viewModel.peakPower,
                    isRecording: viewModel.isRecording
                )
                .frame(height: 120)
                .padding(.horizontal, Spacing.xl)

                // Duration
                Text(viewModel.formattedDuration)
                    .font(.system(size: 48, weight: .light))
                    .foregroundColor(.textPrimary)
                    .monospacedDigit()

                // Status Text
                Text(statusText)
                    .font(Typography.body)
                    .foregroundColor(.textSecondary)
            }

            Spacer()

            // Controls
            VStack(spacing: Spacing.lg) {
                // Permission Request (if needed)
                if !viewModel.hasPermission && viewModel.recordingState == .idle {
                    VStack(spacing: Spacing.md) {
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
                    // Recording Controls
                    HStack(spacing: Spacing.xl) {
                        // Delete Button (when stopped)
                        if viewModel.recordingState == .stopped {
                            Button(action: {
                                Task {
                                    await viewModel.cancelRecording()
                                }
                            }) {
                                Image(systemName: "trash.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.error)
                                    .frame(width: 64, height: 64)
                                    .background(Color.error.opacity(0.1))
                                    .clipShape(Circle())
                            }
                        }

                        // Main Button
                        Button(action: {
                            Task {
                                await handleMainButtonTap()
                            }
                        }) {
                            ZStack {
                                Circle()
                                    .fill(mainButtonColor)
                                    .frame(width: 80, height: 80)
                                    .shadow(color: mainButtonColor.opacity(0.3), radius: 12, x: 0, y: 4)

                                Image(systemName: mainButtonIcon)
                                    .font(.system(size: 32, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                        }
                        .disabled(!viewModel.hasPermission)

                        // Pause/Resume Button (when recording)
                        if viewModel.recordingState == .recording || viewModel.recordingState == .paused {
                            Button(action: {
                                if viewModel.isPaused {
                                    viewModel.resumeRecording()
                                } else {
                                    viewModel.pauseRecording()
                                }
                            }) {
                                Image(systemName: viewModel.isPaused ? "play.fill" : "pause.fill")
                                    .font(.system(size: 24))
                                    .foregroundColor(.primary)
                                    .frame(width: 64, height: 64)
                                    .background(Color.primary.opacity(0.1))
                                    .clipShape(Circle())
                            }
                        }

                        // Save Button (when stopped)
                        if viewModel.recordingState == .stopped {
                            Button(action: {
                                showingSaveDialog = true
                            }) {
                                Image(systemName: "checkmark")
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundColor(.success)
                                    .frame(width: 64, height: 64)
                                    .background(Color.success.opacity(0.1))
                                    .clipShape(Circle())
                            }
                        }
                    }
                    .padding(.vertical, Spacing.lg)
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
            return "Recording..."
        case .paused:
            return "Paused"
        case .stopped:
            return "Recording complete"
        }
    }

    private var mainButtonIcon: String {
        switch viewModel.recordingState {
        case .idle:
            return "circle.fill"
        case .recording, .paused:
            return "stop.fill"
        case .stopped:
            return "arrow.clockwise"
        }
    }

    private var mainButtonColor: Color {
        switch viewModel.recordingState {
        case .idle:
            return .error
        case .recording, .paused:
            return .error
        case .stopped:
            return .primary
        }
    }

    // MARK: - Actions
    private func handleMainButtonTap() async {
        switch viewModel.recordingState {
        case .idle:
            await viewModel.startRecording()
        case .recording, .paused:
            _ = await viewModel.stopRecording()
        case .stopped:
            // Reset and start new recording
            viewModel.reset()
            await viewModel.startRecording()
        }
    }
}

// MARK: - Waveform View
struct WaveformView: View {
    let averagePower: Float
    let peakPower: Float
    let isRecording: Bool

    @State private var barHeights: [CGFloat] = Array(repeating: 0.2, count: 40)

    var body: some View {
        HStack(alignment: .center, spacing: 4) {
            ForEach(0..<barHeights.count, id: \.self) { index in
                RoundedRectangle(cornerRadius: 2)
                    .fill(barColor(for: index))
                    .frame(width: 3)
                    .frame(height: barHeights[index] * 120)
            }
        }
        .onChange(of: averagePower) { _, newValue in
            if isRecording {
                updateWaveform(with: newValue)
            }
        }
        .onChange(of: isRecording) { _, newValue in
            if !newValue {
                resetWaveform()
            }
        }
    }

    private func barColor(for index: Int) -> Color {
        let normalizedHeight = barHeights[index]
        if normalizedHeight > 0.7 {
            return .error
        } else if normalizedHeight > 0.4 {
            return .primary
        } else {
            return .primary.opacity(0.3)
        }
    }

    private func updateWaveform(with power: Float) {
        // Convert dB to normalized value
        let minDb: Float = -60
        let maxDb: Float = 0
        let clampedPower = max(minDb, min(maxDb, power))
        let normalized = CGFloat((clampedPower - minDb) / (maxDb - minDb))

        // Shift bars left and add new value
        barHeights.removeFirst()
        barHeights.append(max(0.2, normalized))
    }

    private func resetWaveform() {
        barHeights = Array(repeating: 0.2, count: 40)
    }
}

#Preview {
    RecordingSheet { url, title in
        print("Recording saved: \(title) at \(url)")
    }
}
