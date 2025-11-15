//
//  GlassEffect.swift
//  her-notes
//
//  Created by Claude on 11/15/25.
//

import SwiftUI

/// Glass effect styles for liquid glass design
enum GlassStyle {
    case thin       // Subtle glass for backgrounds
    case regular    // Standard glass for cards
    case thick      // Heavy glass for prominent elements

    var material: Material {
        switch self {
        case .thin: return .ultraThinMaterial
        case .regular: return .regularMaterial
        case .thick: return .thickMaterial
        }
    }

    var opacity: Double {
        switch self {
        case .thin: return 0.6
        case .regular: return 0.7
        case .thick: return 0.8
        }
    }
}

/// ViewModifier for applying glass effect
struct GlassModifier: ViewModifier {
    let style: GlassStyle
    var cornerRadius: CGFloat = BorderRadius.lg
    var borderColor: Color = .white
    var borderOpacity: Double = 0.2

    func body(content: Content) -> some View {
        content
            .background(
                ZStack {
                    // Blur material
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(style.material)

                    // Subtle tint
                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(Color.primary.opacity(0.05))
                }
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(
                        LinearGradient(
                            colors: [
                                borderColor.opacity(borderOpacity),
                                borderColor.opacity(borderOpacity * 0.5)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(
                color: Color.primary.opacity(0.1),
                radius: 10,
                x: 0,
                y: 4
            )
    }
}

extension View {
    func glassEffect(
        style: GlassStyle = .regular,
        cornerRadius: CGFloat = BorderRadius.lg,
        borderColor: Color = .white,
        borderOpacity: Double = 0.2
    ) -> some View {
        modifier(GlassModifier(
            style: style,
            cornerRadius: cornerRadius,
            borderColor: borderColor,
            borderOpacity: borderOpacity
        ))
    }
}
