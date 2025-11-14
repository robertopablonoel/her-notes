//
//  NewMinutesSheet.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct NewMinutesSheet: View {
    @Environment(\.dismiss) var dismiss

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("New minutes")
                    .font(Typography.h3)
                    .foregroundColor(.textPrimary)

                Spacer()

                Button(action: {}) {
                    Text("Auto Detect")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.textSecondary)
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.sm)
                        .background(Color.backgroundSecondary)
                        .cornerRadius(BorderRadius.sm)
                }

                Button(action: { dismiss() }) {
                    Image(systemName: "xmark")
                        .foregroundColor(.textSecondary)
                        .font(.system(size: 20))
                }
            }
            .padding(Spacing.md)

            Spacer()
                .frame(height: Spacing.xl)

            // Options
            VStack(spacing: Spacing.md) {
                OptionButtonView(
                    icon: "mic.fill",
                    title: "Start audio recording",
                    color: Color.primary
                ) {
                    // Action for recording
                }

                OptionButtonView(
                    icon: "folder.fill",
                    title: "Upload from files",
                    color: Color.primary
                ) {
                    // Action for file upload
                }

                OptionButtonView(
                    icon: "play.rectangle.fill",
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

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                Image(systemName: icon)
                    .font(.system(size: 24))
                    .foregroundColor(color)
                    .frame(width: 24, height: 24)

                Text(title)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.textPrimary)

                Spacer()
            }
            .padding(Spacing.md)
            .background(Color.primaryLight)
            .cornerRadius(BorderRadius.md)
        }
    }
}

#Preview {
    NewMinutesSheet()
}
