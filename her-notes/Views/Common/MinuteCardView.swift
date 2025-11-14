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

    var body: some View {
        HStack(alignment: .center, spacing: Spacing.md) {
            // Icon Container
            ZStack {
                LinearGradient(
                    colors: [Color.blue, Color.purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                Image(systemName: "chart.bar.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 20))
            }
            .frame(width: 48, height: 48)
            .clipShape(Circle())

            // Content
            VStack(alignment: .leading, spacing: 4) {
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
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(Spacing.md)
        .background(Color.background)
        .cornerRadius(BorderRadius.md)
        .shadow(color: Color.black.opacity(0.08), radius: 8, x: 0, y: 2)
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
