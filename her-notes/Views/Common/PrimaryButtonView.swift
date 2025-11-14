//
//  PrimaryButtonView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct PrimaryButtonView: View {
    let title: String
    var icon: String? = nil
    var isLoading: Bool = false
    var isDisabled: Bool = false
    var variant: ButtonVariant = .primary
    let action: () -> Void
    @ObservedObject var themeManager = ThemeManager.shared

    enum ButtonVariant {
        case primary
        case secondary
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.sm) {
                if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    if let icon = icon {
                        Image(systemName: icon)
                    }
                    Text(title)
                        .font(Typography.button)
                }
            }
            .foregroundColor(variant == .primary ? .white : .primary)
            .frame(maxWidth: .infinity)
            .frame(height: 56)
            .background(variant == .primary ? Color.primary : Color.primaryLight)
            .cornerRadius(BorderRadius.md)
        }
        .disabled(isDisabled || isLoading)
        .opacity(isDisabled ? 0.5 : 1.0)
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.md)
    }
}

#Preview {
    VStack(spacing: 16) {
        PrimaryButtonView(
            title: "+ New Minutes",
            icon: "plus",
            action: {}
        )

        PrimaryButtonView(
            title: "Secondary Button",
            variant: .secondary,
            action: {}
        )

        PrimaryButtonView(
            title: "Loading...",
            isLoading: true,
            action: {}
        )
    }
    .padding()
}
