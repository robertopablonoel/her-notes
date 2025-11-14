//
//  DetailView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct DetailView: View {
    let minute: Minute
    @State private var selectedTab = 0
    @Environment(\.dismiss) var dismiss
    @ObservedObject var themeManager = ThemeManager.shared

    let tabs = ["Notes", "Transcript", "Chat"]

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Starry Background (shows only for Starry Night theme)
            if themeManager.currentTheme.hasAnimatedBackground {
                StarryBackgroundView()
            } else {
                Color.background
                    .ignoresSafeArea()
            }

            VStack(spacing: 0) {
                // Custom Navigation Header
                HStack {
                    Button(action: { dismiss() }) {
                        HStack(spacing: 4) {
                            Image(systemName: "chevron.left")
                            Text("Back")
                        }
                        .foregroundColor(.primary)
                        .font(Typography.body)
                    }

                    Spacer()

                    Button(action: {}) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.primary)
                            .font(.system(size: 20))
                    }
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.md)
                .background(Color.background)
                .overlay(
                    Rectangle()
                        .frame(height: 0.5)
                        .foregroundColor(.border),
                    alignment: .bottom
                )

                // Title Section
                VStack(alignment: .leading, spacing: 4) {
                    Text(minute.title)
                        .font(Typography.h1)
                        .foregroundColor(.textPrimary)

                    Text("\(formattedDate(minute.createdAt)) • \(formattedDuration(minute.duration))")
                        .font(Typography.caption)
                        .foregroundColor(.textSecondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.md)

                // Custom Tab Bar
                CustomTabView(tabs: tabs, selectedTab: $selectedTab)

                // Tab Content
                TabView(selection: $selectedTab) {
                    // Notes Tab
                    NotesTabView()
                        .tag(0)

                    // Transcript Tab
                    TranscriptTabView()
                        .tag(1)

                    // Chat Tab
                    ChatTabView()
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }

            // Floating Play Button
            Button(action: {}) {
                Image(systemName: "play.fill")
                    .foregroundColor(.white)
                    .font(.system(size: 24))
                    .frame(width: 64, height: 64)
                    .background(Color.primary)
                    .clipShape(Circle())
                    .shadow(color: Color.primary.opacity(0.3), radius: 12, x: 0, y: 4)
            }
            .padding(Spacing.lg)
        }
        .navigationBarHidden(true)
    }

    private func formattedDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "M/d/yyyy, h:mm a"
        return formatter.string(from: date)
    }

    private func formattedDuration(_ seconds: TimeInterval) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return "\(mins) min, \(secs) sec"
    }
}

// MARK: - Tab Content Views

struct NotesTabView: View {
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                Text("Last Week's Report")
                    .font(Typography.h2)
                    .foregroundColor(.textPrimary)

                VStack(alignment: .leading, spacing: Spacing.sm) {
                    BulletPoint(text: "Offer submission rate: 85%")
                    BulletPoint(text: "Conversion rate: 62%")
                    BulletPoint(text: "Top performing agent: Sarah with 15 closings")
                }

                Text("Offer Submission and Conversion")
                    .font(Typography.h2)
                    .foregroundColor(.textPrimary)
                    .padding(.top, Spacing.md)

                VStack(alignment: .leading, spacing: Spacing.sm) {
                    BulletPoint(text: "Increased by 5% from previous week")
                    BulletPoint(text: "Most offers came from online leads")
                    BulletPoint(text: "Average time to close: 45 days")
                }
            }
            .padding(Spacing.md)
            .padding(.bottom, 100) // Space for play button
        }
    }
}

struct TranscriptTabView: View {
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                TranscriptEntryView(
                    speakerId: 1,
                    speakerName: "Speaker 1",
                    timestamp: "00:04",
                    text: "Hey, good morning everyone. Let's start with last week's report.",
                    color: Color.speaker1
                )

                TranscriptEntryView(
                    speakerId: 2,
                    speakerName: "Speaker 2",
                    timestamp: "00:12",
                    text: "Morning! I have the numbers ready. Our offer submission rate was at 85%.",
                    color: Color.speaker2
                )

                TranscriptEntryView(
                    speakerId: 1,
                    speakerName: "Speaker 1",
                    timestamp: "00:24",
                    text: "That's excellent. What about the conversion rate?",
                    color: Color.speaker1
                )

                TranscriptEntryView(
                    speakerId: 2,
                    speakerName: "Speaker 2",
                    timestamp: "00:28",
                    text: "Conversion was at 62%, which is up 5% from last week.",
                    color: Color.speaker2
                )
            }
            .padding(.bottom, 100) // Space for play button
        }
    }
}

struct TranscriptEntryView: View {
    let speakerId: Int
    let speakerName: String
    let timestamp: String
    let text: String
    let color: Color
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.sm) {
            HStack(spacing: Spacing.sm) {
                // Speaker Badge
                ZStack {
                    Circle()
                        .fill(color)
                        .frame(width: 24, height: 24)

                    Text("\(speakerId)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundColor(.white)
                }

                Text(speakerName)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.textPrimary)

                Spacer()

                Text(timestamp)
                    .font(.system(size: 14))
                    .foregroundColor(.textSecondary)
            }

            Text(text)
                .font(Typography.body)
                .foregroundColor(.textPrimary)
                .padding(.leading, 32)
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
    }
}

struct ChatTabView: View {
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    // AI Initial Message
                    HStack(alignment: .top, spacing: Spacing.sm) {
                        Circle()
                            .fill(Color.primary)
                            .frame(width: 32, height: 32)

                        Text("Hi! I'm here to assist you with your note: Weekly Report. How can I help?")
                            .font(Typography.body)
                            .foregroundColor(.textPrimary)
                            .padding(Spacing.md)
                            .background(Color.backgroundSecondary)
                            .cornerRadius(BorderRadius.lg)
                    }
                    .padding(.horizontal, Spacing.md)

                    // Suggested Actions
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: Spacing.sm) {
                            SuggestedActionButton(title: "List action items")
                            SuggestedActionButton(title: "Draft follow-up email")
                            SuggestedActionButton(title: "Summarize key points")
                        }
                        .padding(.horizontal, Spacing.md)
                    }
                }
                .padding(.vertical, Spacing.md)
            }

            Spacer()

            // Chat Input
            HStack(spacing: Spacing.sm) {
                TextField("Message...", text: .constant(""))
                    .font(Typography.body)
                    .padding(Spacing.md)
                    .background(Color.backgroundSecondary)
                    .cornerRadius(BorderRadius.pill)

                Button(action: {}) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 36))
                        .foregroundColor(.primary)
                }
            }
            .padding(Spacing.md)
            .background(Color.background)
            .overlay(
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundColor(.border),
                alignment: .top
            )
        }
    }
}

struct SuggestedActionButton: View {
    let title: String
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        Button(action: {}) {
            Text(title)
                .font(.system(size: 15))
                .foregroundColor(.textPrimary)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(Color.backgroundSecondary)
                .cornerRadius(BorderRadius.pill)
        }
    }
}

struct BulletPoint: View {
    let text: String
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            Text("•")
                .font(Typography.body)
                .foregroundColor(.textPrimary)
            Text(text)
                .font(Typography.body)
                .foregroundColor(.textPrimary)
        }
    }
}

#Preview {
    NavigationStack {
        DetailView(
            minute: Minute(
                id: "1",
                title: "Weekly Report",
                createdAt: Date(),
                duration: 1363,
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
            )
        )
    }
}
