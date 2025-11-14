//
//  Colors.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

extension Color {
    // Primary Colors - Soft Pink/Rose
    static let primary = Color(hex: "E91E63")  // Vibrant pink
    static let primaryLight = Color(hex: "FCE4EC")  // Very light pink
    static let primaryDark = Color(hex: "C2185B")  // Deep rose

    // Background Colors - Warm and soft
    static let background = Color(hex: "FFF8FA")  // Subtle pink-tinted white
    static let backgroundSecondary = Color(hex: "FFF0F5")  // Lavender blush
    static let backgroundTertiary = Color(hex: "FFE4EC")  // Soft pink

    // Text Colors - Softer blacks and grays
    static let textPrimary = Color(hex: "2D2D2D")  // Softer black
    static let textSecondary = Color(hex: "9E9E9E")  // Warm gray
    static let textTertiary = Color(hex: "BDBDBD")  // Light gray

    // Border Colors - Pink-tinted
    static let border = Color(hex: "F8E1E8")  // Light pink border
    static let borderLight = Color(hex: "FCF0F4")  // Very light pink border

    // Status Colors - Feminine palette
    static let success = Color(hex: "81C784")  // Soft green
    static let error = Color(hex: "F48FB1")  // Soft pink (error)
    static let warning = Color(hex: "FFB74D")  // Soft orange
    static let info = Color(hex: "CE93D8")  // Soft purple

    // Speaker Colors - Feminine palette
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
