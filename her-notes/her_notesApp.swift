//
//  her_notesApp.swift
//  her-notes
//
//  Created by Roberto Noel on 11/14/25.
//

import SwiftUI
import SwiftData

@main
struct her_notesApp: App {
    @State private var storageService = StorageService.shared

    var body: some Scene {
        WindowGroup {
            HomeView()
                .modelContainer(storageService.modelContainer)
        }
    }
}
