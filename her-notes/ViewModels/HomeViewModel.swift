//
//  HomeViewModel.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class HomeViewModel {
    // MARK: - Published State
    var minutes: [Minute] = []
    var searchText: String = ""
    var selectedTags: [String] = []
    var showNewNotesSheet: Bool = false
    var showSettingsSheet: Bool = false
    var showTagCreationSheet: Bool = false
    var isLoading: Bool = false
    var errorMessage: String?

    // MARK: - Computed Properties
    var filteredMinutes: [Minute] {
        var result = minutes

        // Filter by search text
        if !searchText.isEmpty {
            result = result.filter { minute in
                minute.title.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Filter by selected tags
        if !selectedTags.isEmpty {
            result = result.filter { minute in
                !minute.tags.filter { selectedTags.contains($0) }.isEmpty
            }
        }

        return result
    }

    var hasMinutes: Bool {
        !minutes.isEmpty
    }

    // MARK: - Services
    private let storageService: StorageService

    // MARK: - Initialization
    init(storageService: StorageService = .shared) {
        self.storageService = storageService
    }

    // MARK: - Data Loading
    func loadMinutes() async {
        isLoading = true
        errorMessage = nil

        do {
            minutes = try storageService.fetchAllMinutes()
        } catch {
            errorMessage = "Failed to load minutes: \(error.localizedDescription)"
            print("Error loading minutes: \(error)")
        }

        isLoading = false
    }

    func refreshMinutes() async {
        await loadMinutes()
    }

    // MARK: - Search & Filter
    func clearSearch() {
        searchText = ""
    }

    func toggleTag(_ tag: String) {
        if selectedTags.contains(tag) {
            selectedTags.removeAll { $0 == tag }
        } else {
            selectedTags.append(tag)
        }
    }

    func clearFilters() {
        searchText = ""
        selectedTags = []
    }

    // MARK: - Minute Actions
    func deleteMinute(_ minute: Minute) async {
        do {
            try storageService.deleteMinute(minute)
            await loadMinutes()
        } catch {
            errorMessage = "Failed to delete minute: \(error.localizedDescription)"
            print("Error deleting minute: \(error)")
        }
    }

    func createSampleMinute() async {
        let sampleMinute = Minute(
            title: "Sample Meeting",
            createdAt: Date(),
            duration: 1200, // 20 minutes
            metadata: MinuteMetadata(
                recordingDate: Date(),
                fileSize: 1024000,
                source: .recording
            )
        )

        do {
            try storageService.saveMinute(sampleMinute)
            await loadMinutes()
        } catch {
            errorMessage = "Failed to create sample minute: \(error.localizedDescription)"
            print("Error creating sample minute: \(error)")
        }
    }

    // MARK: - Sheet Actions
    func showNewNoteSheet() {
        showNewNotesSheet = true
    }

    func dismissNewNoteSheet() {
        showNewNotesSheet = false
    }

    func showSettings() {
        showSettingsSheet = true
    }

    func dismissSettings() {
        showSettingsSheet = false
    }

    func showTagCreation() {
        showTagCreationSheet = true
    }

    func dismissTagCreation() {
        showTagCreationSheet = false
    }
}
