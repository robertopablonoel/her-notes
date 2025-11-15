//
//  ProcessingView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct ProcessingView: View {
    let minute: Minute
    let audioFileURL: URL?
    @State private var viewModel: ProcessingViewModel
    @Environment(\.dismiss) var dismiss

    init(minute: Minute, audioFileURL: URL? = nil) {
        print("🟢 ProcessingView init called")
        print("🟢 Minute ID: \(minute.id), Title: \(minute.title)")
        print("🟢 Minute audioUrl: \(String(describing: minute.audioUrl))")
        self.minute = minute
        self.audioFileURL = audioFileURL
        _viewModel = State(initialValue: ProcessingViewModel(minute: minute))
    }

    var body: some View {
        VStack(spacing: 0) {
            // Debug - always visible
            Text("PROCESSING VIEW LOADED")
                .foregroundColor(.red)
                .font(.system(size: 20, weight: .bold))
                .padding()

            // Header
            HStack {
                Spacer()
                Text("her-notes")
                    .font(Typography.h3)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            .overlay(
                Button(action: {
                    if viewModel.isComplete {
                        dismiss()
                    } else {
                        // TODO: Show confirmation dialog
                        viewModel.cancel()
                        dismiss()
                    }
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.textSecondary)
                        .font(.system(size: 20))
                }
                .padding(.trailing, Spacing.md),
                alignment: .trailing
            )
            .padding(.vertical, Spacing.md)
            .background(Color.background)
            .overlay(
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundColor(.border),
                alignment: .bottom
            )

            Spacer()

            // Processing Card
            VStack(alignment: .leading, spacing: Spacing.lg) {
                ForEach(viewModel.steps) { step in
                    ProcessingStepView(
                        step: step.title,
                        icon: step.icon,
                        isCompleted: step.rawValue < viewModel.currentStep.rawValue,
                        isCurrent: step == viewModel.currentStep,
                        progress: step == viewModel.currentStep ? viewModel.progress : 0
                    )
                }
            }
            .padding(Spacing.lg)
            .background(Color.background)
            .cornerRadius(BorderRadius.lg)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
            .padding(Spacing.xl)

            // Status Message
            Text(viewModel.statusMessage)
                .font(Typography.body)
                .foregroundColor(.textPrimary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.xl)

            // Helper Text
            if viewModel.isProcessing {
                Text("For longer recordings, this might take a minute or two. Don't leave the page.")
                    .font(Typography.caption)
                    .foregroundColor(.textSecondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.xl)
                    .padding(.top, Spacing.sm)
            }

            // Error Message
            if let error = viewModel.errorMessage {
                VStack(spacing: Spacing.sm) {
                    Text(error)
                        .font(Typography.caption)
                        .foregroundColor(.error)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.xl)
                        .padding(.top, Spacing.md)

                    Button(action: {
                        Task {
                            await viewModel.retry()
                        }
                    }) {
                        Text("Retry")
                            .font(Typography.body)
                            .foregroundColor(.white)
                            .padding(.horizontal, Spacing.lg)
                            .padding(.vertical, Spacing.sm)
                            .background(Color.primary)
                            .cornerRadius(BorderRadius.md)
                    }
                }
            }

            // Done Button (shown when complete)
            if viewModel.isComplete {
                Button(action: {
                    dismiss()
                }) {
                    Text("View Notes")
                        .font(Typography.body)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, Spacing.md)
                        .background(Color.primary)
                        .cornerRadius(BorderRadius.md)
                }
                .padding(.horizontal, Spacing.xl)
                .padding(.top, Spacing.lg)
            }

            Spacer()
        }
        .background(Color.backgroundSecondary)
        .task {
            print("🔵 ProcessingView .task started")
            print("🔵 audioFileURL param: \(String(describing: audioFileURL))")
            print("🔵 minute.audioUrl: \(String(describing: minute.audioUrl))")

            // Use provided audioFileURL or fall back to minute's audioUrl
            let audioURL = audioFileURL ?? minute.audioUrl
            if let audioURL = audioURL {
                print("🔵 Starting processing with URL: \(audioURL)")
                await viewModel.startProcessing(audioFileURL: audioURL)
            } else {
                print("🔴 ERROR: No audio URL found!")
            }
        }
    }
}

struct ProcessingStepView: View {
    let step: String
    let icon: String
    let isCompleted: Bool
    let isCurrent: Bool
    let progress: Double

    var body: some View {
        HStack(spacing: Spacing.md) {
            // Progress Indicator
            ZStack {
                if isCompleted {
                    Circle()
                        .fill(Color.success)
                        .frame(width: 32, height: 32)
                    Image(systemName: "checkmark")
                        .foregroundColor(.white)
                        .font(.system(size: 14, weight: .bold))
                } else if isCurrent {
                    Circle()
                        .stroke(Color.border, lineWidth: 3)
                        .frame(width: 32, height: 32)
                    Circle()
                        .trim(from: 0, to: progress)
                        .stroke(Color.primary, lineWidth: 3)
                        .frame(width: 32, height: 32)
                        .rotationEffect(.degrees(-90))
                        .animation(.linear(duration: 0.3), value: progress)
                } else {
                    Circle()
                        .stroke(Color.border, lineWidth: 3)
                        .frame(width: 32, height: 32)
                }
            }

            // Icon
            Image(systemName: icon)
                .font(.system(size: 16))
                .foregroundColor(isCurrent ? .primary : .textSecondary)
                .frame(width: 24)

            // Step Label
            Text(step)
                .font(.system(size: 16, weight: isCurrent ? .semibold : .regular))
                .foregroundColor(isCurrent ? .textPrimary : .textSecondary)

            Spacer()

            // Percentage
            if isCurrent {
                Text("\(Int(progress * 100))%")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)
            }
        }
    }
}

#Preview {
    ProcessingView(
        minute: Minute(
            title: "Test Recording",
            duration: 1200,
            metadata: MinuteMetadata(
                recordingDate: Date(),
                fileSize: 1024000,
                source: .recording
            )
        ),
        audioFileURL: nil
    )
    .modelContainer(StorageService.shared.modelContainer)
}
