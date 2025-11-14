//
//  MinuteCardView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct MinuteCardView: View {
    let minute: Minute
    let onMenuPress: () -> Void
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.md) {
            // Icon Container
            ZStack {
                LinearGradient(
                    colors: [Color.primary, Color.primary.opacity(0.7)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "note.text")
                    .foregroundColor(.white)
                    .font(.system(size: 20, weight: .medium))
            }
            .frame(width: 52, height: 52)
            .clipShape(RoundedRectangle(cornerRadius: BorderRadius.md))

            // Content
            VStack(alignment: .leading, spacing: 6) {
                Text(minute.title)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.textPrimary)

                Text("\(formattedTime(minute.createdAt)) • \(formattedDuration(minute.duration))")
                    .font(.system(size: 14))
                    .foregroundColor(.textSecondary)
            }

            Spacer()

            // Menu Button
            Button(action: onMenuPress) {
                Image(systemName: "ellipsis")
                    .foregroundColor(.textSecondary)
                    .font(.system(size: 18))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(Spacing.md)
        .background(
            RoundedRectangle(cornerRadius: BorderRadius.lg)
                .fill(Color.background)
                .shadow(color: Color.primary.opacity(0.08), radius: 12, x: 0, y: 4)
        )
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
    }

    private func formattedTime(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: date)
    }

    private func formattedDuration(_ seconds: TimeInterval) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return "\(mins) min, \(secs) sec"
    }
}

#Preview {
    MinuteCardView(
        minute: Minute(
            id: "1",
            title: "Weekly Report",
            createdAt: Date(),
            duration: 1363, // 22 min 43 sec
            audioUrl: nil,
            status: .completed,
            processingProgress: nil,
            notes: nil,
            transcript: nil,
            tags: [],
            metadata: MinuteMetadata(
                recordingDate: Date(),
                fileSize: 1024000,
                source: .recording
            )
        ),
        onMenuPress: {}
    )
    .padding()
}
