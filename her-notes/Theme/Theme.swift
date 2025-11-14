//
//  Theme.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

enum ThemeType: String, CaseIterable, Identifiable {
    case pinkBlossom = "Pink Blossom"
    case lavenderDreams = "Lavender Dreams"
    case mintFresh = "Mint Fresh"
    case peachyKeen = "Peachy Keen"
    case roseGold = "Rose Gold"
    case starryNight = "Starry Night"

    var id: String { rawValue }

    var colors: ThemeColors {
        switch self {
        case .pinkBlossom:
            return ThemeColors(
                primary: Color(hex: "E91E63"),
                primaryLight: Color(hex: "FCE4EC"),
                primaryDark: Color(hex: "C2185B"),
                background: Color(hex: "FFF8FA"),
                backgroundSecondary: Color(hex: "FFF0F5"),
                backgroundTertiary: Color(hex: "FFE4EC"),
                textPrimary: Color(hex: "2D2D2D"),
                textSecondary: Color(hex: "6E6E6E"),  // Darker for better contrast
                textTertiary: Color(hex: "8E8E8E"),  // Darker for better contrast
                border: Color(hex: "F8E1E8"),
                borderLight: Color(hex: "FCF0F4"),
                success: Color(hex: "81C784"),
                error: Color(hex: "F48FB1"),
                warning: Color(hex: "FFB74D"),
                info: Color(hex: "CE93D8")
            )
        case .lavenderDreams:
            return ThemeColors(
                primary: Color(hex: "9C27B0"),
                primaryLight: Color(hex: "F3E5F5"),
                primaryDark: Color(hex: "7B1FA2"),
                background: Color(hex: "FBF9FC"),
                backgroundSecondary: Color(hex: "F5F0F8"),
                backgroundTertiary: Color(hex: "EDE7F6"),
                textPrimary: Color(hex: "2D2D2D"),
                textSecondary: Color(hex: "6E6E6E"),  // Darker for better contrast
                textTertiary: Color(hex: "8E8E8E"),  // Darker for better contrast
                border: Color(hex: "E1BEE7"),
                borderLight: Color(hex: "F3E5F5"),
                success: Color(hex: "81C784"),
                error: Color(hex: "CE93D8"),
                warning: Color(hex: "FFB74D"),
                info: Color(hex: "BA68C8")
            )
        case .mintFresh:
            return ThemeColors(
                primary: Color(hex: "26A69A"),
                primaryLight: Color(hex: "E0F2F1"),
                primaryDark: Color(hex: "00897B"),
                background: Color(hex: "F9FDFB"),
                backgroundSecondary: Color(hex: "E0F2F1"),
                backgroundTertiary: Color(hex: "B2DFDB"),
                textPrimary: Color(hex: "2D2D2D"),
                textSecondary: Color(hex: "6E6E6E"),  // Darker for better contrast
                textTertiary: Color(hex: "8E8E8E"),  // Darker for better contrast
                border: Color(hex: "B2DFDB"),
                borderLight: Color(hex: "E0F2F1"),
                success: Color(hex: "66BB6A"),
                error: Color(hex: "EF5350"),
                warning: Color(hex: "FFA726"),
                info: Color(hex: "4DB6AC")
            )
        case .peachyKeen:
            return ThemeColors(
                primary: Color(hex: "FF7043"),
                primaryLight: Color(hex: "FFE0DB"),
                primaryDark: Color(hex: "F4511E"),
                background: Color(hex: "FFFAF9"),
                backgroundSecondary: Color(hex: "FFEBE5"),
                backgroundTertiary: Color(hex: "FFCCBC"),
                textPrimary: Color(hex: "2D2D2D"),
                textSecondary: Color(hex: "6E6E6E"),  // Darker for better contrast
                textTertiary: Color(hex: "8E8E8E"),  // Darker for better contrast
                border: Color(hex: "FFCCBC"),
                borderLight: Color(hex: "FFE0DB"),
                success: Color(hex: "81C784"),
                error: Color(hex: "EF5350"),
                warning: Color(hex: "FFB74D"),
                info: Color(hex: "FF8A65")
            )
        case .roseGold:
            return ThemeColors(
                primary: Color(hex: "D4AF37"),
                primaryLight: Color(hex: "FFF9E6"),
                primaryDark: Color(hex: "B8962B"),
                background: Color(hex: "FFFCF5"),
                backgroundSecondary: Color(hex: "FFF9E6"),
                backgroundTertiary: Color(hex: "FFE4B3"),
                textPrimary: Color(hex: "2D2D2D"),
                textSecondary: Color(hex: "6E6E6E"),  // Darker for better contrast
                textTertiary: Color(hex: "8E8E8E"),  // Darker for better contrast
                border: Color(hex: "F5E6C3"),
                borderLight: Color(hex: "FFF9E6"),
                success: Color(hex: "81C784"),
                error: Color(hex: "E57373"),
                warning: Color(hex: "FFB74D"),
                info: Color(hex: "FFD54F")
            )
        case .starryNight:
            return ThemeColors(
                primary: Color(hex: "9D8FE8"),  // Soft periwinkle
                primaryLight: Color(hex: "1A1A2E").opacity(0.3),  // Very transparent
                primaryDark: Color(hex: "6B5FCD"),  // Deeper periwinkle
                background: Color.clear,  // Transparent - stars show through
                backgroundSecondary: Color(hex: "1A1A2E").opacity(0.85),  // More opaque for legibility
                backgroundTertiary: Color(hex: "0F3460").opacity(0.7),  // More opaque
                textPrimary: Color(hex: "FFFFFF"),  // Pure white
                textSecondary: Color(hex: "E8E8F0"),  // Brighter lavender white for better contrast
                textTertiary: Color(hex: "B0B0C8"),  // Lighter muted lavender
                border: Color(hex: "4A4A6E").opacity(0.5),  // More visible border
                borderLight: Color(hex: "6A6A8E").opacity(0.3),  // Slightly more visible
                success: Color(hex: "7DCEA0"),  // Soft mint
                error: Color(hex: "F8A7BA"),  // Soft pink
                warning: Color(hex: "FFD88A"),  // Soft gold
                info: Color(hex: "A8C8E8")  // Soft sky blue
            )
        }
    }

    var icon: String {
        switch self {
        case .pinkBlossom: return "🌸"
        case .lavenderDreams: return "💜"
        case .mintFresh: return "🌿"
        case .peachyKeen: return "🍑"
        case .roseGold: return "✨"
        case .starryNight: return "🌙"
        }
    }

    var description: String {
        switch self {
        case .pinkBlossom: return "Soft and romantic pink tones"
        case .lavenderDreams: return "Dreamy purple and lavender hues"
        case .mintFresh: return "Fresh and calming mint greens"
        case .peachyKeen: return "Warm and cozy peachy oranges"
        case .roseGold: return "Elegant and luxurious gold tones"
        case .starryNight: return "Mystical dark blues with celestial vibes"
        }
    }

    var hasAnimatedBackground: Bool {
        self == .starryNight
    }
}

struct ThemeColors {
    let primary: Color
    let primaryLight: Color
    let primaryDark: Color
    let background: Color
    let backgroundSecondary: Color
    let backgroundTertiary: Color
    let textPrimary: Color
    let textSecondary: Color
    let textTertiary: Color
    let border: Color
    let borderLight: Color
    let success: Color
    let error: Color
    let warning: Color
    let info: Color
}
