//
//  DetailView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct DetailView: View {
    let minute: Minute
    @State private var viewModel: DetailViewModel
    @State private var chatViewModel: ChatViewModel
    @Environment(\.dismiss) var dismiss
    @ObservedObject var themeManager = ThemeManager.shared

    init(minute: Minute) {
        self.minute = minute
        _viewModel = State(initialValue: DetailViewModel(minute: minute))
        _chatViewModel = State(initialValue: ChatViewModel(minute: minute))
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Gradient Background
            LinearGradient(
                colors: [
                    Color.background,
                    Color.primaryLight.opacity(0.15),
                    Color.background
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .ignoresSafeArea()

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

                    Button(action: {
                        viewModel.share()
                    }) {
                        Image(systemName: "square.and.arrow.up")
                            .foregroundColor(.primary)
                            .font(.system(size: 20))
                    }
                }
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.md)
                .background(.ultraThinMaterial)
                .overlay(
                    Rectangle()
                        .frame(height: 0.5)
                        .foregroundColor(.white.opacity(0.2)),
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
                CustomTabView(
                    tabs: DetailViewModel.DetailTab.allCases.map { $0.rawValue },
                    selectedTab: Binding(
                        get: { DetailViewModel.DetailTab.allCases.firstIndex(of: viewModel.selectedTab) ?? 0 },
                        set: { viewModel.selectTab(DetailViewModel.DetailTab.allCases[$0]) }
                    )
                )

                // Tab Content
                TabView(selection: Binding(
                    get: { DetailViewModel.DetailTab.allCases.firstIndex(of: viewModel.selectedTab) ?? 0 },
                    set: { viewModel.selectTab(DetailViewModel.DetailTab.allCases[$0]) }
                )) {
                    // Notes Tab
                    NotesTabView(minute: minute)
                        .tag(0)

                    // Transcript Tab
                    TranscriptTabView(minute: minute, viewModel: viewModel)
                        .tag(1)

                    // Chat Tab
                    ChatTabView(viewModel: chatViewModel)
                        .tag(2)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }

            // Floating Play Button (hidden on chat tab)
            if viewModel.selectedTab != .chat {
                Button(action: {
                    viewModel.togglePlayback()
                }) {
                    Image(systemName: viewModel.isPlaying ? "pause.fill" : "play.fill")
                        .foregroundColor(.white)
                        .font(.system(size: 24))
                        .frame(width: 64, height: 64)
                        .background(
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color.primary, Color.primary.opacity(0.8)],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                        )
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 2)
                        )
                        .shadow(color: Color.primary.opacity(0.4), radius: 15, x: 0, y: 5)
                }
                .padding(Spacing.lg)
            }
        }
        .navigationBarHidden(true)
        .task {
            await chatViewModel.loadMessages()
        }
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
    let minute: Minute
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.lg) {
                if let notes = minute.notes {
                    // Render markdown using SwiftUI's built-in support
                    Text(.init(notes.markdown))
                        .font(Typography.body)
                        .foregroundColor(.textPrimary)
                        .textSelection(.enabled)
                } else {
                    // Placeholder when no notes available
                    EmptyStateView(
                        icon: "doc.text",
                        title: "No notes yet",
                        subtitle: "Notes will appear here once processing is complete"
                    )
                    .padding(.top, 100)
                }
            }
            .padding(Spacing.md)
            .padding(.bottom, 100) // Space for play button
        }
    }
}

struct TranscriptTabView: View {
    let minute: Minute
    let viewModel: DetailViewModel
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Spacing.md) {
                if let transcript = minute.transcript {
                    ForEach(transcript.entries) { entry in
                        let speakerColor = getSpeakerColor(for: entry.speakerId)
                        TranscriptEntryView(
                            speakerId: entry.speakerId,
                            speakerName: entry.speakerName,
                            timestamp: entry.timestampDisplay,
                            text: entry.text,
                            color: speakerColor,
                            onTap: {
                                viewModel.seekToTranscriptEntry(entry)
                            }
                        )
                    }
                } else {
                    // Placeholder when no transcript available
                    EmptyStateView(
                        icon: "waveform",
                        title: "No transcript yet",
                        subtitle: "Transcript will appear here once processing is complete"
                    )
                    .padding(.top, 100)
                }
            }
            .padding(.bottom, 100) // Space for play button
        }
    }

    private func getSpeakerColor(for id: Int) -> Color {
        let colors: [Color] = [.speaker1, .speaker2, .speaker3, .speaker4]
        return colors[id % colors.count]
    }
}

struct TranscriptEntryView: View {
    let speakerId: Int
    let speakerName: String
    let timestamp: String
    let text: String
    let color: Color
    let onTap: () -> Void
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        Button(action: onTap) {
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
                    .multilineTextAlignment(.leading)
            }
            .padding(.horizontal, Spacing.md)
            .padding(.vertical, Spacing.sm)
        }
        .glassEffect(style: .thin, cornerRadius: BorderRadius.md)
        .buttonStyle(.plain)
        .padding(.horizontal, Spacing.sm)
    }
}

struct ChatTabView: View {
    @Bindable var viewModel: ChatViewModel
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.md) {
                    if viewModel.hasMessages {
                        // Display actual chat messages
                        ForEach(viewModel.messages) { message in
                            ChatMessageView(message: message)
                        }
                    } else {
                        // Initial state with suggested actions
                        HStack(alignment: .top, spacing: Spacing.sm) {
                            Circle()
                                .fill(Color.primary)
                                .frame(width: 32, height: 32)

                            Text("Hi! I'm here to assist you with your note: \(viewModel.minute.title). How can I help?")
                                .font(Typography.body)
                                .foregroundColor(.textPrimary)
                                .padding(Spacing.md)
                                .background(Color.backgroundSecondary)
                                .cornerRadius(BorderRadius.lg)
                        }
                        .padding(.horizontal, Spacing.md)

                        // Suggested Actions
                        if !viewModel.suggestedActions.isEmpty {
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: Spacing.sm) {
                                    ForEach(viewModel.suggestedActions) { action in
                                        SuggestedActionButton(
                                            title: action.label,
                                            action: {
                                                Task {
                                                    await viewModel.sendSuggestedAction(action)
                                                }
                                            }
                                        )
                                    }
                                }
                                .padding(.horizontal, Spacing.md)
                            }
                        }
                    }

                    // Loading indicator
                    if viewModel.isSendingMessage {
                        HStack {
                            ProgressView()
                            Text("Thinking...")
                                .font(Typography.caption)
                                .foregroundColor(.textSecondary)
                        }
                        .padding(.horizontal, Spacing.md)
                    }
                }
                .padding(.vertical, Spacing.md)
            }

            // Chat Input
            HStack(spacing: Spacing.sm) {
                TextField("Message...", text: $viewModel.inputText)
                    .font(Typography.body)
                    .padding(Spacing.md)
                    .glassEffect(style: .thin, cornerRadius: BorderRadius.pill)
                    .disabled(viewModel.isSendingMessage)

                Button(action: {
                    Task {
                        await viewModel.sendMessage()
                    }
                }) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 36))
                        .foregroundColor(viewModel.canSendMessage ? .primary : .textSecondary)
                }
                .disabled(!viewModel.canSendMessage)
            }
            .padding(Spacing.md)
            .background(.ultraThinMaterial)
            .overlay(
                Rectangle()
                    .frame(height: 0.5)
                    .foregroundColor(.white.opacity(0.2)),
                alignment: .top
            )
        }
    }
}

struct ChatMessageView: View {
    let message: ChatMessage
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        HStack(alignment: .top, spacing: Spacing.sm) {
            if message.type == .ai {
                Circle()
                    .fill(Color.primary)
                    .frame(width: 32, height: 32)
            }

            Text(message.content)
                .font(Typography.body)
                .foregroundColor(.textPrimary)
                .padding(Spacing.md)
                .background(
                    Group {
                        if message.type == .user {
                            RoundedRectangle(cornerRadius: BorderRadius.lg)
                                .fill(Color.primaryLight)
                        } else {
                            RoundedRectangle(cornerRadius: BorderRadius.lg)
                                .fill(.regularMaterial)
                        }
                    }
                )
                .overlay(
                    RoundedRectangle(cornerRadius: BorderRadius.lg)
                        .stroke(Color.white.opacity(0.2), lineWidth: 1)
                )

            if message.type == .user {
                Spacer()
            }
        }
        .padding(.horizontal, Spacing.md)
    }
}

struct SuggestedActionButton: View {
    let title: String
    let action: () -> Void
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15))
                .foregroundColor(.primary)
                .padding(.horizontal, Spacing.md)
                .padding(.vertical, Spacing.sm)
                .background(Color.primaryLight)
                .cornerRadius(BorderRadius.pill)
                .overlay(
                    RoundedRectangle(cornerRadius: BorderRadius.pill)
                        .stroke(Color.primary.opacity(0.2), lineWidth: 1)
                )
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
                title: "Weekly Report",
                duration: 1363,
                metadata: MinuteMetadata(
                    recordingDate: Date(),
                    fileSize: 1024000,
                    source: .recording
                )
            )
        )
    }
    .modelContainer(StorageService.shared.modelContainer)
}
