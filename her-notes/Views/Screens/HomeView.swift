//
//  HomeView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct HomeView: View {
    @State private var searchText = ""
    @State private var showNewNotesSheet = false
    @State private var showSettingsSheet = false
    @State private var notes: [Minute] = []  // Will be populated with sample data
    @ObservedObject var themeManager = ThemeManager.shared

    var filteredNotes: [Minute] {
        if searchText.isEmpty {
            return notes
        } else {
            return notes.filter { note in
                note.title.localizedCaseInsensitiveContains(searchText)
            }
        }
    }

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // Starry Background (shows only for Starry Night theme)
                if themeManager.currentTheme.hasAnimatedBackground {
                    StarryBackgroundView()
                } else {
                    Color.background
                        .ignoresSafeArea()
                }

                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Text("Unlimited")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.sm)
                            .overlay(
                                RoundedRectangle(cornerRadius: BorderRadius.sm)
                                    .stroke(Color.primary, lineWidth: 1.5)
                            )

                        Spacer()

                        Button(action: {}) {
                            Image(systemName: "questionmark.circle")
                                .foregroundColor(.textSecondary)
                                .font(.system(size: 24))
                        }

                        Button(action: {
                            showSettingsSheet = true
                        }) {
                            Image(systemName: "gearshape")
                                .foregroundColor(.textSecondary)
                                .font(.system(size: 24))
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.vertical, Spacing.md)

                    // Main Content
                    if notes.isEmpty {
                        EmptyStateView(
                            icon: "note.text",
                            title: "No notes yet",
                            subtitle: "Tap the button below to create your first note"
                        )
                    } else {
                        VStack(spacing: 0) {
                            // Search Bar
                            SearchBarView(searchText: $searchText)
                                .padding(.vertical, Spacing.sm)

                            // Create Tag Button
                            HStack {
                                Button(action: {}) {
                                    HStack(spacing: Spacing.sm) {
                                        Image(systemName: "plus")
                                            .font(.system(size: 12, weight: .semibold))
                                        Text("Create tag")
                                            .font(.system(size: 15, weight: .medium))
                                    }
                                    .foregroundColor(.primary)
                                    .padding(.horizontal, Spacing.md)
                                    .padding(.vertical, Spacing.sm)
                                    .background(Color.primaryLight)
                                    .cornerRadius(BorderRadius.pill)
                                }
                                Spacer()
                            }
                            .padding(.horizontal, Spacing.md)
                            .padding(.bottom, Spacing.sm)

                            // Notes List
                            ScrollView {
                                LazyVStack(spacing: 0) {
                                    ForEach(filteredNotes) { note in
                                        NavigationLink(value: note) {
                                            MinuteCardView(
                                                minute: note,
                                                onMenuPress: {}
                                            )
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(.bottom, 100) // Space for button
                            }
                        }

                    }
                }

                // Floating New Note Button
                PrimaryButtonView(
                    title: "+ New Note",
                    action: {
                        showNewNotesSheet = true
                    }
                )
                .padding(.bottom, Spacing.md)
            }
            .navigationDestination(for: Minute.self) { note in
                DetailView(minute: note)
            }
            .sheet(isPresented: $showNewNotesSheet) {
                NewMinutesSheet()
            }
            .sheet(isPresented: $showSettingsSheet) {
                SettingsView()
            }
        }
        .onAppear {
            loadSampleData()
        }
    }

    private func loadSampleData() {
        // Sample data for testing UI
        notes = [
            Minute(
                id: "1",
                title: "Weekly Report",
                createdAt: Date(),
                duration: 1363,  // 22 min 43 sec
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
            Minute(
                id: "2",
                title: "Team Standup",
                createdAt: Date().addingTimeInterval(-3600),
                duration: 900,  // 15 min
                audioUrl: nil,
                status: .completed,
                processingProgress: nil,
                notes: nil,
                transcript: nil,
                tags: [],
                metadata: MinuteMetadata(
                    recordingDate: Date(),
                    fileSize: 512000,
                    source: .recording
                )
            )
        ]
    }
}

#Preview {
    HomeView()
}
