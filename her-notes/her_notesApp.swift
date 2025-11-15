//
//  her_notesApp.swift
//  her-notes
//
//  Created by Roberto Noel on 11/14/25.
//

import SwiftUI
import SwiftData
import AVFoundation
import FirebaseCore

@main
struct her_notesApp: App {
    @State private var storageService = StorageService.shared

    init() {
        // Initialize Firebase
        FirebaseApp.configure()

        // Load environment variables from .env file
        EnvironmentLoader.load()

        // Request microphone permission on first launch
        requestMicrophonePermissionOnFirstLaunch()
    }

    var body: some Scene {
        WindowGroup {
            HomeView()
                .modelContainer(storageService.modelContainer)
        }
    }

    private func requestMicrophonePermissionOnFirstLaunch() {
        let hasAskedBefore = UserDefaults.standard.bool(forKey: "hasAskedMicrophonePermission")

        if !hasAskedBefore {
            // Check if permission is already determined
            let status = AVAudioSession.sharedInstance().recordPermission

            if status == .undetermined {
                // Request permission
                AVAudioSession.sharedInstance().requestRecordPermission { granted in
                    UserDefaults.standard.set(true, forKey: "hasAskedMicrophonePermission")
                    print("Microphone permission: \(granted ? "granted" : "denied")")
                }
            } else {
                // Already determined (granted or denied)
                UserDefaults.standard.set(true, forKey: "hasAskedMicrophonePermission")
            }
        }
    }
}
