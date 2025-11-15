//
//  ProcessingView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI
import SwiftData

struct ProcessingView: View {
    let minuteId: String
    let audioFileURL: URL?
    let onComplete: () -> Void
    @State private var viewModel: ProcessingViewModel?
    @State private var hasStartedProcessing = false
    @State private var minute: Minute?
    @Environment(\.dismiss) var dismiss
    @Environment(\.modelContext) private var modelContext

    init(minuteId: String, audioFileURL: URL? = nil, onComplete: @escaping () -> Void = {}) {
        print("🟢 ProcessingView init called with ID: \(minuteId)")
        self.minuteId = minuteId
        self.audioFileURL = audioFileURL
        self.onComplete = onComplete
    }

    private func fetchMinute() {
        let fetchDescriptor = FetchDescriptor<Minute>(
            predicate: #Predicate { $0.id == minuteId }
        )
        minute = try? modelContext.fetch(fetchDescriptor).first
        if let minute = minute {
            print("🟢 Fetched minute: \(minute.id), Title: \(minute.title)")
            print("🟢 Minute audioUrl: \(String(describing: minute.audioUrl))")
            viewModel = ProcessingViewModel(minute: minute)
        }
    }

    var body: some View {
        Group {
            if let viewModel = viewModel, let minute = minute {
                contentView(viewModel: viewModel, minute: minute)
            } else {
                VStack {
                    Text("Loading...")
                        .foregroundColor(.textSecondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color.backgroundSecondary)
            }
        }
        .onAppear {
            if minute == nil {
                fetchMinute()
            }
        }
        .onChange(of: minute) { oldValue, newValue in
            // When minute becomes available, start processing in a detached task
            if let newValue = newValue, let viewModel = viewModel, !hasStartedProcessing {
                hasStartedProcessing = true

                print("🔵 Starting processing via onChange")
                print("🔵 audioFileURL param: \(String(describing: audioFileURL))")
                print("🔵 minute.audioUrl: \(String(describing: newValue.audioUrl))")

                // Use detached task to avoid cancellation issues
                Task.detached { @MainActor in
                    let audioURL = audioFileURL ?? newValue.audioUrl
                    if let audioURL = audioURL {
                        print("🔵 Starting processing with URL: \(audioURL)")
                        await viewModel.startProcessing(audioFileURL: audioURL)
                    } else {
                        print("🔴 ERROR: No audio URL found!")
                    }
                }
            }
        }
        .onChange(of: viewModel?.currentStep) { oldValue, newValue in
            // Auto-dismiss when processing reaches completed step
            if newValue == .completed, let vm = viewModel, vm.isComplete {
                print("🟢 Processing complete, auto-dismissing in 1 second...")
                Task {
                    try? await Task.sleep(for: .seconds(1))
                    onComplete()
                }
            }
        }
    }

    @ViewBuilder
    private func contentView(viewModel: ProcessingViewModel, minute: Minute) -> some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Spacer()
                Button(action: {
                    if viewModel.isComplete {
                        onComplete()
                    } else {
                        // TODO: Show confirmation dialog
                        viewModel.cancel()
                        onComplete()
                    }
                }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.textSecondary)
                        .font(.system(size: 20))
                }
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.md)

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

            Spacer()
        }
        .background(Color.backgroundSecondary)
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
    ProcessingView(minuteId: "preview-id", audioFileURL: nil)
        .modelContainer(StorageService.shared.modelContainer)
}
