//
//  HomeView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @State private var viewModel = HomeViewModel()
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        NavigationStack {
            ZStack(alignment: .bottom) {
                // Gradient Background
                LinearGradient(
                    colors: [
                        Color.background,
                        Color.primaryLight.opacity(0.1),
                        Color.background
                    ],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    HStack {
                        Text("Unlimited")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(.primary)
                            .padding(.horizontal, Spacing.md)
                            .padding(.vertical, Spacing.sm)
                            .background(Color.primaryLight)
                            .cornerRadius(BorderRadius.pill)
                            .overlay(
                                RoundedRectangle(cornerRadius: BorderRadius.pill)
                                    .stroke(Color.primary, lineWidth: 1)
                            )

                        Spacer()

                        Button(action: {
                            viewModel.showSettings()
                        }) {
                            Image(systemName: "gearshape")
                                .foregroundColor(.primary)
                                .font(.system(size: 22))
                                .frame(width: 40, height: 40)
                                .background(Color.primaryLight)
                                .clipShape(Circle())
                        }
                    }
                    .padding(.horizontal, Spacing.md)
                    .padding(.top, Spacing.md)
                    .padding(.bottom, Spacing.sm)

                    // Main Content
                    if !viewModel.hasMinutes {
                        EmptyStateView(
                            icon: "note.text",
                            title: "No notes yet",
                            subtitle: "Tap the button below to create your first note"
                        )
                    } else {
                        VStack(spacing: 0) {
                            // Search Bar
                            SearchBarView(searchText: $viewModel.searchText)
                                .padding(.vertical, Spacing.sm)

                            // Create Tag Button
                            HStack {
                                Button(action: {
                                    viewModel.showTagCreation()
                                }) {
                                    HStack(spacing: Spacing.sm) {
                                        Image(systemName: "plus.circle.fill")
                                            .font(.system(size: 16))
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
                                    ForEach(viewModel.filteredMinutes) { note in
                                        NavigationLink(value: note) {
                                            MinuteCardView(
                                                minute: note,
                                                onMenuPress: {
                                                    // TODO: Show menu for delete, share, etc.
                                                }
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
                        viewModel.showNewNoteSheet()
                    }
                )
                .padding(.bottom, Spacing.md)
            }
            .navigationDestination(for: Minute.self) { note in
                DetailView(minute: note)
            }
            .sheet(isPresented: $viewModel.showNewNotesSheet) {
                NewMinutesSheet()
            }
            .sheet(isPresented: $viewModel.showSettingsSheet) {
                SettingsView()
            }
            .sheet(isPresented: $viewModel.showTagCreationSheet) {
                // TODO: Implement TagCreationSheet in Phase 5
                Text("Tag creation coming in Phase 5")
                    .padding()
            }
        }
        .task {
            await viewModel.loadMinutes()
        }
        .onChange(of: viewModel.showNewNotesSheet) { oldValue, newValue in
            // Reload minutes when returning from new notes sheet
            if oldValue == true && newValue == false {
                Task {
                    await viewModel.loadMinutes()
                }
            }
        }
    }
}

#Preview {
    HomeView()
        .modelContainer(StorageService.shared.modelContainer)
}
