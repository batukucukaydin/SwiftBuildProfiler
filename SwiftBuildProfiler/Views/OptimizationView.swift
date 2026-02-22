//
//  OptimizationView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData

struct OptimizationView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @Query(sort: \OptimizationSuggestion.estimatedSavings, order: .reverse) var suggestions: [OptimizationSuggestion]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader(
                    title: "Optimization Opportunities",
                    icon: "bolt.fill",
                    subtitle: "\(suggestions.count) suggestions"
                )

                // Summary Card
                summaryCard

                // Suggestion Cards
                ForEach(suggestions, id: \.id) { suggestion in
                    suggestionCard(suggestion)
                }
            }
            .padding(24)
        }
        .background(Color.surfacePrimary)
    }

    // MARK: - Summary Card

    private var summaryCard: some View {
        HStack(spacing: 24) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Total Potential Savings")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.textSecondary)
                Text(analyzer.formattedDuration(totalSavings))
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(Color.profilerGreen)

                let build = analyzer.latestBuild
                if let build = build {
                    let pct = (totalSavings / build.totalDuration) * 100
                    Text(String(format: "%.1f%% faster builds", pct))
                        .font(.system(size: 12, weight: .medium))
                        .foregroundStyle(Color.profilerGreen.opacity(0.8))
                }
            }

            Spacer()

            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .stroke(Color.white.opacity(0.05), lineWidth: 8)
                        .frame(width: 80, height: 80)

                    let build = analyzer.latestBuild
                    let fraction = build.map { totalSavings / $0.totalDuration } ?? 0
                    Circle()
                        .trim(from: 0, to: min(1.0, fraction))
                        .stroke(
                            LinearGradient.greenCyan,
                            style: StrokeStyle(lineWidth: 8, lineCap: .round)
                        )
                        .frame(width: 80, height: 80)
                        .rotationEffect(.degrees(-90))

                    let pctText = build.map { String(format: "%.0f%%", (totalSavings / $0.totalDuration) * 100) } ?? "0%"
                    Text(pctText)
                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.profilerGreen)
                }
                Text("Recoverable")
                    .font(.system(size: 10))
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .padding(20)
        .glassCard()
    }

    // MARK: - Suggestion Card

    @ViewBuilder
    private func suggestionCard(_ suggestion: OptimizationSuggestion) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                PriorityBadge(priority: suggestion.priority)

                Text(suggestion.category)
                    .font(.system(size: 11, weight: .medium))
                    .foregroundStyle(Color.textTertiary)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.white.opacity(0.05))
                    .clipShape(Capsule())

                Spacer()

                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 11))
                    Text("-\(String(format: "%.1fs", suggestion.estimatedSavings))")
                        .font(.system(size: 16, weight: .bold, design: .monospaced))
                }
                .foregroundStyle(Color.profilerGreen)
            }

            // Title
            Text(suggestion.title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.textPrimary)

            // Detail
            Text(suggestion.detail)
                .font(.system(size: 13))
                .foregroundStyle(Color.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(4)

            // Affected file
            if !suggestion.affectedFile.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "doc.text")
                        .font(.system(size: 11))
                    Text(suggestion.affectedFile)
                        .font(.system(size: 12, design: .monospaced))
                }
                .foregroundStyle(Color.textTertiary)
                .padding(8)
                .background(Color.white.opacity(0.03))
                .clipShape(RoundedRectangle(cornerRadius: 6))
            }

            // Savings bar
            HStack(spacing: 8) {
                Text("Estimated savings:")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.textTertiary)
                AnimatedProgressBar(
                    progress: suggestion.estimatedSavings / 15.0,
                    color: priorityColor(suggestion.priority)
                )
                .frame(maxWidth: 200)
            }
        }
        .padding(16)
        .overlay(
            Rectangle()
                .fill(priorityColor(suggestion.priority))
                .frame(width: 3),
            alignment: .leading
        )
        .glassCard(cornerRadius: 14)
    }

    private var totalSavings: Double {
        suggestions.reduce(0) { $0 + $1.estimatedSavings }
    }

    private func priorityColor(_ priority: OptimizationPriority) -> Color {
        switch priority {
        case .high: return .profilerRed
        case .medium: return .profilerOrange
        case .low: return .profilerGreen
        }
    }
}
