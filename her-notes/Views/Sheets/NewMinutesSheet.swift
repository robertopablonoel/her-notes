//
//  NewMinutesSheet.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI
import SwiftData
import AVFoundation

// Wrapper to make String ID Identifiable for fullScreenCover
struct ProcessingMinuteId: Identifiable {
    let id: String
}

struct NewMinutesSheet: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var themeManager = ThemeManager.shared
    @State private var showRecordingSheet = false
    @State private var showFileImporter = false
    @State private var processingMinuteId: ProcessingMinuteId?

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
                    showRecordingSheet = true
                }

                OptionButtonView(
                    icon: "doc.fill",
                    title: "Upload from files",
                    color: Color.primary
                ) {
                    showFileImporter = true
                }

                OptionButtonView(
                    icon: "play.circle.fill",
                    title: "YouTube Video",
                    color: Color.primary
                ) {
                    // TODO: Implement in Phase 5
                }
            }
            .padding(.horizontal, Spacing.md)

            Spacer()
        }
        .background(Color.background)
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
        .sheet(isPresented: $showRecordingSheet) {
            RecordingSheet { url, title, duration in
                Task {
                    await handleRecordingComplete(url: url, title: title, duration: duration)
                }
            }
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.audio],
            allowsMultipleSelection: false
        ) { result in
            handleFileImport(result: result)
        }
        .fullScreenCover(item: $processingMinuteId) { minuteIdWrapper in
            ProcessingView(minuteId: minuteIdWrapper.id)
                .onDisappear {
                    // Dismiss the parent sheet after processing completes
                    dismiss()
                }
        }
    }

    // MARK: - Actions
    private func handleRecordingComplete(url: URL, title: String, duration: TimeInterval) async {
        print("🟡 handleRecordingComplete called")
        print("🟡 URL: \(url)")
        print("🟡 Title: \(title)")
        print("🟡 Duration from recorder: \(duration) seconds (\(Int(duration) / 60) min, \(Int(duration) % 60) sec)")

        // Create a new minute with the recording
        let minute = Minute(
            title: title,
            duration: duration,
            audioUrl: url,
            metadata: MinuteMetadata(
                recordingDate: Date(),
                fileSize: getFileSize(url: url),
                source: .recording
            )
        )

        print("🟡 Created Minute object with duration: \(minute.duration)")

        print("🟡 Created minute with ID: \(minute.id)")

        // Save to database
        do {
            try StorageService.shared.saveMinute(minute)
            print("🟡 Minute saved successfully")

            // Show processing view - ensure on main thread
            await MainActor.run {
                processingMinuteId = ProcessingMinuteId(id: minute.id)
                print("🟡 Set processingMinuteId: \(minute.id)")
                print("🟡 This will automatically trigger fullScreenCover")
            }
        } catch {
            print("🔴 Failed to save minute: \(error)")
        }
    }

    private func handleFileImport(result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }

            // Copy file to app directory
            Task {
                do {
                    let copiedURL = try await copyAudioFile(url)

                    // Calculate audio duration
                    let duration = await getAudioDuration(url: copiedURL)
                    print("🟡 Imported file duration: \(duration) seconds")

                    let minute = Minute(
                        title: "Imported Audio",
                        duration: duration,
                        audioUrl: copiedURL,
                        metadata: MinuteMetadata(
                            recordingDate: Date(),
                            fileSize: getFileSize(url: copiedURL),
                            source: .upload
                        )
                    )

                    try StorageService.shared.saveMinute(minute)

                    // Show processing view - ensure on main thread
                    await MainActor.run {
                        processingMinuteId = ProcessingMinuteId(id: minute.id)
                    }
                } catch {
                    print("Failed to import file: \(error)")
                }
            }
        case .failure(let error):
            print("File import failed: \(error)")
        }
    }

    private func copyAudioFile(_ sourceURL: URL) async throws -> URL {
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let audioDirectory = documentsPath.appendingPathComponent(Config.Storage.audioDirectory, isDirectory: true)

        // Create directory if needed
        if !FileManager.default.fileExists(atPath: audioDirectory.path) {
            try FileManager.default.createDirectory(at: audioDirectory, withIntermediateDirectories: true)
        }

        // Generate unique filename
        let filename = sourceURL.lastPathComponent
        let destinationURL = audioDirectory.appendingPathComponent(filename)

        // Copy file
        if FileManager.default.fileExists(atPath: destinationURL.path) {
            try FileManager.default.removeItem(at: destinationURL)
        }

        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
        return destinationURL
    }

    private func getFileSize(url: URL) -> Int64 {
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: url.path),
              let fileSize = attributes[.size] as? Int64 else {
            return 0
        }
        return fileSize
    }

    private func getAudioDuration(url: URL) async -> TimeInterval {
        print("🟡 getAudioDuration called with URL: \(url)")
        print("🟡 File exists at URL: \(FileManager.default.fileExists(atPath: url.path))")

        let asset = AVAsset(url: url)
        do {
            let duration = try await asset.load(.duration)
            let seconds = CMTimeGetSeconds(duration)
            print("🟡 CMTime duration: \(duration)")
            print("🟡 Duration in seconds: \(seconds)")
            return seconds
        } catch {
            print("🔴 Failed to load audio duration: \(error)")
            print("🔴 Error type: \(type(of: error))")
            return 0
        }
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
