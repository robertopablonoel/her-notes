//
//  EmptyStateView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct EmptyStateView: View {
    let icon: String  // SF Symbol name
    let title: String
    let subtitle: String
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            // Icon Wrapper
            ZStack {
                Circle()
                    .fill(Color.primaryLight)
                    .frame(width: 80, height: 80)

                Image(systemName: icon)
                    .font(.system(size: 32))
                    .foregroundColor(.primary)
            }
            .padding(.bottom, Spacing.lg)

            // Title
            Text(title)
                .font(Typography.h1)
                .foregroundColor(.textPrimary)
                .padding(.bottom, Spacing.sm)

            // Subtitle
            Text(subtitle)
                .font(Typography.body)
                .foregroundColor(.textSecondary)
                .multilineTextAlignment(.center)

            Spacer()
        }
        .padding(.horizontal, 40)
    }
}

#Preview {
    EmptyStateView(
        icon: "clock",
        title: "No minutes yet",
        subtitle: "Tap the button below to start"
    )
}
