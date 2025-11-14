//
//  NewMinutesSheet.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct NewMinutesSheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("New Note")
                    .font(Typography.h3)
                    .foregroundColor(.textPrimary)

                Spacer()

                Button(action: {}) {
                    Text("Auto Detect")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.primary)
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.sm)
                        .background(Color.primaryLight)
                        .cornerRadius(BorderRadius.md)
                }

                Button(action: { dismiss() }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textSecondary)
                        .font(.system(size: 24))
                }
            }
            .padding(Spacing.md)

            Spacer()
                .frame(height: Spacing.xl)

            // Options
            VStack(spacing: Spacing.md) {
                OptionButtonView(
                    icon: "waveform.circle.fill",
                    title: "Start audio recording",
                    color: Color.primary
                ) {
                    // Action for recording
                }

                OptionButtonView(
                    icon: "doc.fill",
                    title: "Upload from files",
                    color: Color.primary
                ) {
                    // Action for file upload
                }

                OptionButtonView(
                    icon: "play.circle.fill",
                    title: "YouTube Video",
                    color: Color.primary
                ) {
                    // Action for YouTube
                }
            }
            .padding(.horizontal, Spacing.md)

            Spacer()
        }
        .background(Color.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

struct OptionButtonView: View {
    let icon: String
    let title: String
    let color: Color
    let action: () -> Void
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 48, height: 48)

                    Image(systemName: icon)
                        .font(.system(size: 22))
                        .foregroundColor(color)
                }

                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.textPrimary)

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.textTertiary)
            }
            .padding(Spacing.md)
            .background(Color.backgroundSecondary)
            .cornerRadius(BorderRadius.lg)
        }
    }
}

#Preview {
    NewMinutesSheet()
}
