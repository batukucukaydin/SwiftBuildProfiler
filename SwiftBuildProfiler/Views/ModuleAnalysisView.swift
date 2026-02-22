//
//  ModuleAnalysisView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData
import Charts

struct ModuleAnalysisView: View {
    @Query(sort: \ModuleProfile.totalCompileTime, order: .reverse) var modules: [ModuleProfile]

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                SectionHeader(
                    title: "Module Analysis",
                    icon: "square.stack.3d.up.fill",
                    subtitle: "\(modules.count) modules"
                )

                // Bar Chart
                chartSection

                // Module Cards
                moduleGrid
            }
            .padding(24)
        }
        .background(Color.surfacePrimary)
    }

    // MARK: - Chart

    private var chartSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Compile Time by Module")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.textSecondary)

            Chart(modules, id: \.id) { module in
                BarMark(
                    x: .value("Time", module.totalCompileTime),
                    y: .value("Module", module.moduleName)
                )
                .foregroundStyle(barColor(for: module.status))
                .cornerRadius(4)
                .annotation(position: .trailing, spacing: 6) {
                    Text(String(format: "%.0fs", module.totalCompileTime))
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundStyle(Color.textSecondary)
                }
            }
            .chartXAxis {
                AxisMarks {
                    AxisValueLabel()
                        .foregroundStyle(Color.textTertiary)
                    AxisGridLine()
                        .foregroundStyle(Color.white.opacity(0.05))
                }
            }
            .chartYAxis {
                AxisMarks {
                    AxisValueLabel()
                        .foregroundStyle(Color.textSecondary)
                }
            }
            .frame(height: CGFloat(modules.count) * 36 + 40)
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Module Grid

    private var moduleGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 14) {
            ForEach(modules, id: \.id) { module in
                moduleCard(module)
            }
        }
    }

    @ViewBuilder
    private func moduleCard(_ module: ModuleProfile) -> some View {
        VStack(spacing: 10) {
            // Icon
            ZStack {
                Circle()
                    .fill(barColor(for: module.status).opacity(0.12))
                    .frame(width: 44, height: 44)
                Image(systemName: moduleIcon(for: module.moduleName))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(barColor(for: module.status))
            }

            Text(module.moduleName)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.textPrimary)

            Text(String(format: "%.0fs", module.totalCompileTime))
                .font(.system(size: 24, weight: .bold, design: .monospaced))
                .foregroundStyle(barColor(for: module.status))

            HStack(spacing: 12) {
                VStack(spacing: 2) {
                    Text("\(module.fileCount)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.textPrimary)
                    Text("Files")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.textTertiary)
                }
                Divider().frame(height: 20).overlay(Color.surfaceBorder)
                VStack(spacing: 2) {
                    Text(String(format: "%.2fs", module.averageFileTime))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.textPrimary)
                    Text("Avg/File")
                        .font(.system(size: 10))
                        .foregroundStyle(Color.textTertiary)
                }
            }

            ModuleStatusBadge(status: module.status)
        }
        .padding(16)
        .frame(maxWidth: .infinity)
        .glassCard(cornerRadius: 14)
    }

    // Helpers

    private func barColor(for status: ModuleStatus) -> Color {
        switch status {
        case .fast: return .profilerGreen
        case .acceptable: return .profilerCyan
        case .needsOptimization: return .profilerOrange
        case .tooComplex: return .profilerRed
        }
    }

    private func moduleIcon(for name: String) -> String {
        switch name.lowercased() {
        case "ui": return "paintbrush.fill"
        case "core": return "cpu"
        case "network": return "network"
        case "media": return "photo.fill"
        case "search": return "magnifyingglass"
        case "analytics": return "chart.bar.fill"
        case "navigation": return "arrow.triangle.turn.up.right.diamond.fill"
        case "payment": return "creditcard.fill"
        case "user": return "person.fill"
        case "system": return "gearshape.fill"
        case "cache": return "internaldrive.fill"
        case "config": return "slider.horizontal.3"
        default: return "square.stack.3d.up.fill"
        }
    }
}
