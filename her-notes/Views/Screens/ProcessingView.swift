//
//  ProcessingView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct ProcessingView: View {
    @Environment(\.dismiss) var dismiss
    @State private var currentStep = 1
    @State private var progress: Double = 0.74

    let steps = [
        "Processing Audio",
        "Transcribing",
        "Identifying Speakers",
        "Taking Notes",
        "Finishing Touches"
    ]

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Spacer()
                Text("Minutes AI")
                    .font(Typography.h3)
                    .foregroundColor(.textPrimary)
                Spacer()
            }
            .overlay(
                Button(action: { dismiss() }) {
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
                ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                    ProcessingStepView(
                        step: step,
                        stepNumber: index + 1,
                        isCompleted: index < currentStep - 1,
                        isCurrent: index == currentStep - 1,
                        progress: index == currentStep - 1 ? progress : 0
                    )
                }
            }
            .padding(Spacing.lg)
            .background(Color.background)
            .cornerRadius(BorderRadius.lg)
            .shadow(color: Color.black.opacity(0.1), radius: 8, x: 0, y: 2)
            .padding(Spacing.xl)

            // Helper Text
            Text("For longer recordings, this might take a minute or two. Don't leave the page.")
                .font(Typography.caption)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, Spacing.xl)

            Spacer()
        }
        .background(Color.backgroundSecondary)
    }
}

struct ProcessingStepView: View {
    let step: String
    let stepNumber: Int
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
                } else {
                    Circle()
                        .stroke(Color.border, lineWidth: 3)
                        .frame(width: 32, height: 32)
                }
            }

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
    ProcessingView()
}
