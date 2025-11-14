//
//  Colors.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

extension Color {
    // Primary Colors
    static let primary = Color(hex: "007AFF")
    static let primaryLight = Color(hex: "E3F2FD")
    static let primaryDark = Color(hex: "0051D5")

    // Background Colors
    static let background = Color(hex: "FFFFFF")
    static let backgroundSecondary = Color(hex: "F2F2F7")
    static let backgroundTertiary = Color(hex: "E5E5EA")

    // Text Colors
    static let textPrimary = Color(hex: "000000")
    static let textSecondary = Color(hex: "8E8E93")
    static let textTertiary = Color(hex: "C7C7CC")

    // Border Colors
    static let border = Color(hex: "E5E5EA")
    static let borderLight = Color(hex: "F2F2F7")

    // Status Colors
    static let success = Color(hex: "34C759")
    static let error = Color(hex: "FF3B30")
    static let warning = Color(hex: "FF9500")
    static let info = Color(hex: "5856D6")

    // Speaker Colors
    static let speaker1 = Color(hex: "FF3B30")
    static let speaker2 = Color(hex: "5856D6")
    static let speaker3 = Color(hex: "FF9500")
    static let speaker4 = Color(hex: "34C759")
    static let speaker5 = Color(hex: "00C7BE")
    static let speaker6 = Color(hex: "FF2D55")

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
