//
//  CustomTabView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct CustomTabView: View {
    let tabs: [String]
    @Binding var selectedTab: Int
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        HStack(spacing: Spacing.sm) {
            ForEach(0..<tabs.count, id: \.self) { index in
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        selectedTab = index
                    }
                }) {
                    Text(tabs[index])
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundColor(selectedTab == index ? .white : .primary)
                        .padding(.horizontal, Spacing.md)
                        .padding(.vertical, Spacing.sm)
                        .background(selectedTab == index ? Color.primary : Color.primaryLight)
                        .cornerRadius(BorderRadius.pill)
                }
            }
            Spacer()
        }
        .padding(.horizontal, Spacing.md)
        .padding(.vertical, Spacing.sm)
    }
}

#Preview {
    CustomTabView(
        tabs: ["Minutes", "Transcript", "Chat"],
        selectedTab: .constant(0)
    )
}
