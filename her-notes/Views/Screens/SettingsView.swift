//
//  SettingsView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject var themeManager = ThemeManager.shared
    @AppStorage("openai_api_key") private var openAIKey: String = ""

    var body: some View {
        NavigationStack {
            ZStack {
                // Starry Background (shows only for Starry Night theme)
                if themeManager.currentTheme.hasAnimatedBackground {
                    StarryBackgroundView()
                } else {
                    Color.background
                        .ignoresSafeArea()
                }

                ScrollView {
                VStack(spacing: 0) {
                    // API Keys Section
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("API Keys")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.textSecondary)
                            .textCase(.uppercase)
                            .padding(.horizontal, Spacing.md)
                            .padding(.top, Spacing.md)

                        VStack(spacing: 0) {
                            VStack(alignment: .leading, spacing: Spacing.sm) {
                                Text("OpenAI API Key")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundColor(.textPrimary)

                                SecureField("sk-...", text: $openAIKey)
                                    .font(.system(size: 14, design: .monospaced))
                                    .textFieldStyle(.plain)
                                    .padding(Spacing.sm)
                                    .background(Color.background)
                                    .cornerRadius(BorderRadius.sm)
                            }
                            .padding(Spacing.md)
                        }
                        .background(
                            themeManager.currentTheme.hasAnimatedBackground
                            ? Color(hex: "1A1A2E").opacity(0.95)
                            : Color.backgroundSecondary
                        )
                        .cornerRadius(BorderRadius.lg)
                        .padding(.horizontal, Spacing.md)
                    }

                    // Theme Section
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("Theme")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.textSecondary)
                            .textCase(.uppercase)
                            .padding(.horizontal, Spacing.md)
                            .padding(.top, Spacing.md)

                        VStack(spacing: Spacing.sm) {
                            ForEach(ThemeType.allCases) { theme in
                                ThemeOptionButton(
                                    theme: theme,
                                    isSelected: themeManager.currentTheme == theme,
                                    action: {
                                        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                            themeManager.currentTheme = theme
                                        }
                                    }
                                )
                            }
                        }
                        .padding(.horizontal, Spacing.md)
                    }

                    // About Section
                    VStack(alignment: .leading, spacing: Spacing.md) {
                        Text("About")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.textSecondary)
                            .textCase(.uppercase)
                            .padding(.horizontal, Spacing.md)
                            .padding(.top, Spacing.lg)

                        VStack(spacing: 0) {
                            SettingsRow(icon: "info.circle.fill", title: "Version", value: "1.0.0")
                            Divider()
                                .padding(.leading, 56)
                            SettingsRow(icon: "heart.fill", title: "Made with", value: "Love")
                        }
                        .background(
                            themeManager.currentTheme.hasAnimatedBackground
                            ? Color(hex: "1A1A2E").opacity(0.95)  // More opaque for starry night
                            : Color.backgroundSecondary
                        )
                        .cornerRadius(BorderRadius.lg)
                        .padding(.horizontal, Spacing.md)
                    }

                    Spacer()
                        .frame(height: Spacing.xl)
                }
            }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.large)
            .preferredColorScheme(themeManager.currentTheme.hasAnimatedBackground ? .dark : .light)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { dismiss() }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.textSecondary)
                            .font(.system(size: 24))
                    }
                }
            }
        }
    }
}

struct ThemeOptionButton: View {
    let theme: ThemeType
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                // Theme Preview Circle
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [theme.colors.primary, theme.colors.primaryLight],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: 48, height: 48)

                    if isSelected {
                        Image(systemName: "checkmark.circle.fill")
                            .font(.system(size: 24))
                            .foregroundColor(.white)
                    } else {
                        Text(theme.icon)
                            .font(.system(size: 24))
                    }
                }

                // Theme Info
                VStack(alignment: .leading, spacing: 4) {
                    Text(theme.rawValue)
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundColor(.textPrimary)

                    Text(theme.description)
                        .font(.system(size: 14))
                        .foregroundColor(.textSecondary)
                }

                Spacer()

                // Selection Indicator
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(.primary)
                }
            }
            .padding(Spacing.md)
            .background(
                RoundedRectangle(cornerRadius: BorderRadius.lg)
                    .fill(isSelected ? Color.primaryLight : Color.backgroundSecondary)
            )
            .overlay(
                RoundedRectangle(cornerRadius: BorderRadius.lg)
                    .stroke(isSelected ? Color.primary : Color.clear, lineWidth: 2)
            )
        }
    }
}

struct SettingsRow: View {
    let icon: String
    let title: String
    let value: String
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundColor(.primary)
                .frame(width: 24, height: 24)

            Text(title)
                .font(.system(size: 17))
                .foregroundColor(.textPrimary)

            Spacer()

            Text(value)
                .font(.system(size: 17))
                .foregroundColor(.textSecondary)
        }
        .padding(Spacing.md)
    }
}

#Preview {
    SettingsView()
}
