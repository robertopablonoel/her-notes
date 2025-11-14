//
//  ThemeManager.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @Published var currentTheme: ThemeType {
        didSet {
            UserDefaults.standard.set(currentTheme.rawValue, forKey: "selectedTheme")
        }
    }

    private init() {
        if let savedTheme = UserDefaults.standard.string(forKey: "selectedTheme"),
           let theme = ThemeType(rawValue: savedTheme) {
            currentTheme = theme
        } else {
            currentTheme = .pinkBlossom
        }
    }

    var colors: ThemeColors {
        currentTheme.colors
    }
}
