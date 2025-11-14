//
//  StarryBackgroundView.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import SwiftUI

struct StarryBackgroundView: View {
    @State private var stars: [Star] = []

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Deep night sky gradient
                LinearGradient(
                    colors: [
                        Color(hex: "0A0E27"),
                        Color(hex: "1A1A2E"),
                        Color(hex: "16213E")
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                // Stars
                ForEach(stars) { star in
                    Circle()
                        .fill(star.color)
                        .frame(width: star.size, height: star.size)
                        .position(star.position)
                        .opacity(star.opacity)
                        .shadow(color: star.color.opacity(0.6), radius: 2)
                }
            }
            .onAppear {
                generateStars(in: geometry.size)
            }
        }
    }

    private func generateStars(in size: CGSize) {
        stars = (0..<200).map { index in
            // Random yellowish star colors
            let starColors: [Color] = [
                Color(hex: "FFF9E3"),  // Soft cream
                Color(hex: "FFFACD"),  // Lemon chiffon
                Color(hex: "FFE87C"),  // Light golden
                Color(hex: "FFD700"),  // Gold
                Color(hex: "FFF8DC"),  // Cornsilk
                Color(hex: "FFEFD5")   // Papaya whip
            ]

            let startX = CGFloat.random(in: 0...size.width)
            let startY = CGFloat.random(in: 0...size.height)

            let star = Star(
                position: CGPoint(x: startX, y: startY),
                targetPosition: CGPoint(
                    x: startX + CGFloat.random(in: -30...30),
                    y: startY + CGFloat.random(in: -30...30)
                ),
                size: CGFloat.random(in: 0.8...4),
                opacity: Double.random(in: 0.2...1.0),
                duration: Double.random(in: 0.8...2.5),
                moveDuration: Double.random(in: 3...8),
                delay: Double.random(in: 0...2.0),
                color: starColors.randomElement() ?? Color(hex: "FFE87C")
            )

            // Animate the star (twinkling and movement)
            DispatchQueue.main.asyncAfter(deadline: .now() + star.delay) {
                animateStar(at: index)
                animateStarMovement(at: index, in: size)
            }

            return star
        }
    }

    private func animateStar(at index: Int) {
        guard index < stars.count else { return }

        let initialOpacity = stars[index].opacity

        withAnimation(
            .easeInOut(duration: stars[index].duration)
            .repeatForever(autoreverses: true)
        ) {
            // Much more dramatic twinkling - from very dim to very bright
            stars[index].opacity = initialOpacity > 0.5 ? 0.1 : 1.0
        }
    }

    private func animateStarMovement(at index: Int, in size: CGSize) {
        guard index < stars.count else { return }

        let star = stars[index]

        withAnimation(
            .easeInOut(duration: star.moveDuration)
            .repeatForever(autoreverses: true)
        ) {
            // Gently float to target position
            stars[index].position = star.targetPosition
        }
    }
}

struct Star: Identifiable {
    let id = UUID()
    var position: CGPoint
    var targetPosition: CGPoint
    var size: CGFloat
    var opacity: Double
    var duration: Double
    var moveDuration: Double
    var delay: Double
    var color: Color
}

#Preview {
    StarryBackgroundView()
}
