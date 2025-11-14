//
//  Colors.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

extension Color {
    // Dynamic Theme Colors
    static var primary: Color { ThemeManager.shared.colors.primary }
    static var primaryLight: Color { ThemeManager.shared.colors.primaryLight }
    static var primaryDark: Color { ThemeManager.shared.colors.primaryDark }

    static var background: Color { ThemeManager.shared.colors.background }
    static var backgroundSecondary: Color { ThemeManager.shared.colors.backgroundSecondary }
    static var backgroundTertiary: Color { ThemeManager.shared.colors.backgroundTertiary }

    static var textPrimary: Color { ThemeManager.shared.colors.textPrimary }
    static var textSecondary: Color { ThemeManager.shared.colors.textSecondary }
    static var textTertiary: Color { ThemeManager.shared.colors.textTertiary }

    static var border: Color { ThemeManager.shared.colors.border }
    static var borderLight: Color { ThemeManager.shared.colors.borderLight }

    static var success: Color { ThemeManager.shared.colors.success }
    static var error: Color { ThemeManager.shared.colors.error }
    static var warning: Color { ThemeManager.shared.colors.warning }
    static var info: Color { ThemeManager.shared.colors.info }

    // Speaker Colors - Feminine palette (static for now)
    static let speaker1 = Color(hex: "F48FB1")  // Pink
    static let speaker2 = Color(hex: "CE93D8")  // Purple
    static let speaker3 = Color(hex: "FFB74D")  // Peach
    static let speaker4 = Color(hex: "81C784")  // Mint
    static let speaker5 = Color(hex: "80DEEA")  // Aqua
    static let speaker6 = Color(hex: "F06292")  // Rose

    // Helper initializer for hex colors
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
