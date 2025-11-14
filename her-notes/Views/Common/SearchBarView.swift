//
//  SearchBarView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct SearchBarView: View {
    @Binding var searchText: String
    var placeholder: String = "Search notes and transcripts"
    @ObservedObject var themeManager = ThemeManager.shared

    var body: some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.textSecondary)
                .font(.system(size: 16))

            ZStack(alignment: .leading) {
                if searchText.isEmpty {
                    Text(placeholder)
                        .font(Typography.body)
                        .foregroundColor(.textSecondary)
                }
                TextField("", text: $searchText)
                    .font(Typography.body)
                    .foregroundColor(.textPrimary)
            }

            if !searchText.isEmpty {
                Button(action: { searchText = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.textSecondary)
                        .font(.system(size: 16))
                }
            }
        }
        .padding(Spacing.md)
        .background(Color.backgroundSecondary)
        .cornerRadius(10)
        .padding(.horizontal, Spacing.md)
    }
}

#Preview {
    VStack(spacing: 16) {
        SearchBarView(searchText: .constant(""))
        SearchBarView(searchText: .constant("Weekly"))
    }
    .padding()
}
