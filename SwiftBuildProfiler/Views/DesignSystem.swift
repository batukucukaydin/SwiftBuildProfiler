//
//  DesignSystem.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI

// MARK: - Color Palette

extension Color {
    // Primary
    static let profilerCyan = Color(red: 0, green: 0.831, blue: 1)
    static let profilerBlue = Color(red: 0, green: 0.318, blue: 1)
    static let profilerPurple = Color(red: 0.55, green: 0.36, blue: 1)

    // Semantic
    static let profilerGreen = Color(red: 0.318, green: 0.812, blue: 0.4)
    static let profilerOrange = Color(red: 1, green: 0.663, blue: 0.302)
    static let profilerRed = Color(red: 1, green: 0.42, blue: 0.42)
    static let profilerYellow = Color(red: 1, green: 0.85, blue: 0.3)

    // Surfaces
    static let surfacePrimary = Color(red: 0.04, green: 0.04, blue: 0.06)
    static let surfaceCard = Color(red: 0.1, green: 0.1, blue: 0.18)
    static let surfaceElevated = Color(red: 0.14, green: 0.14, blue: 0.22)
    static let surfaceBorder = Color.white.opacity(0.08)

    // Text
    static let textPrimary = Color.white
    static let textSecondary = Color.white.opacity(0.6)
    static let textTertiary = Color.white.opacity(0.35)
}

// MARK: - Gradients

extension LinearGradient {
    static let cyanBlue = LinearGradient(
        colors: [.profilerCyan, .profilerBlue],
        startPoint: .leading,
        endPoint: .trailing
    )
    static let purpleCyan = LinearGradient(
        colors: [.profilerPurple, .profilerCyan],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let greenCyan = LinearGradient(
        colors: [.profilerGreen, .profilerCyan],
        startPoint: .leading,
        endPoint: .trailing
    )
    static let cardBackground = LinearGradient(
        colors: [Color(red: 0.1, green: 0.1, blue: 0.18), Color(red: 0.086, green: 0.13, blue: 0.24)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}

// MARK: - Card Modifier

struct GlassCard: ViewModifier {
    var cornerRadius: CGFloat = 16

    func body(content: Content) -> some View {
        content
            .background(.ultraThinMaterial.opacity(0.3))
            .background(LinearGradient.cardBackground)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .stroke(Color.surfaceBorder, lineWidth: 1)
            )
    }
}

extension View {
    func glassCard(cornerRadius: CGFloat = 16) -> some View {
        modifier(GlassCard(cornerRadius: cornerRadius))
    }
}

// MARK: - Stat Card

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    var color: Color = .profilerCyan
    var trend: String? = nil
    var trendPositive: Bool = true

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(color)
                Spacer()
                if let trend = trend {
                    Text(trend)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(trendPositive ? Color.profilerGreen : Color.profilerRed)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background((trendPositive ? Color.profilerGreen : Color.profilerRed).opacity(0.15))
                        .clipShape(Capsule())
                }
            }

            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundStyle(color)

            Text(title)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(Color.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .glassCard()
    }
}

// MARK: - Severity Badge

struct SeverityBadge: View {
    let severity: WarningSeverity

    var color: Color {
        switch severity {
        case .critical: return .profilerRed
        case .warning: return .profilerOrange
        case .info: return .profilerCyan
        }
    }

    var body: some View {
        Text(severity.label)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.3), lineWidth: 1))
    }
}

// MARK: - Priority Badge

struct PriorityBadge: View {
    let priority: OptimizationPriority

    var color: Color {
        switch priority {
        case .high: return .profilerRed
        case .medium: return .profilerOrange
        case .low: return .profilerGreen
        }
    }

    var body: some View {
        Text(priority.label)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.3), lineWidth: 1))
    }
}

// MARK: - Module Status Badge

struct ModuleStatusBadge: View {
    let status: ModuleStatus

    var color: Color {
        switch status {
        case .fast: return .profilerGreen
        case .acceptable: return .profilerCyan
        case .needsOptimization: return .profilerOrange
        case .tooComplex: return .profilerRed
        }
    }

    var body: some View {
        Text(status.rawValue)
            .font(.system(size: 10, weight: .bold))
            .foregroundStyle(color)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color.opacity(0.15))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(color.opacity(0.3), lineWidth: 1))
    }
}

// MARK: - Section Header

struct SectionHeader: View {
    let title: String
    let icon: String
    var subtitle: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.profilerCyan)
            Text(title)
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.textPrimary)
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 13))
                    .foregroundStyle(Color.textTertiary)
            }
            Spacer()
        }
        .padding(.bottom, 4)
    }
}

// MARK: - Animated Progress Bar

struct AnimatedProgressBar: View {
    let progress: Double
    var color: Color = .profilerCyan
    @State private var animatedProgress: Double = 0

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.white.opacity(0.05))
                    .frame(height: 6)
                RoundedRectangle(cornerRadius: 4)
                    .fill(
                        LinearGradient(
                            colors: [color, color.opacity(0.6)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: geo.size.width * animatedProgress, height: 6)
            }
        }
        .frame(height: 6)
        .onAppear {
            withAnimation(.easeOut(duration: 0.8).delay(0.2)) {
                animatedProgress = min(1.0, progress)
            }
        }
    }
}

// MARK: - Shimmer Effect

struct ShimmerModifier: ViewModifier {
    @State private var isAnimating = false

    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    colors: [.clear, .white.opacity(0.05), .clear],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .rotationEffect(.degrees(25))
                .offset(x: isAnimating ? 300 : -300)
                .animation(
                    .linear(duration: 2.5).repeatForever(autoreverses: false),
                    value: isAnimating
                )
            )
            .onAppear { isAnimating = true }
            .clipped()
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}
