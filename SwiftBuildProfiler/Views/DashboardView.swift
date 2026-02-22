//
//  DashboardView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData
import Charts

struct DashboardView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @Query(sort: \BuildRecord.date, order: .reverse) var builds: [BuildRecord]
    @Query(sort: \FileProfile.compileTime, order: .reverse) var allFiles: [FileProfile]
    @Query(sort: \ModuleProfile.totalCompileTime, order: .reverse) var allModules: [ModuleProfile]

    @State private var animateStats = false

    private var latestBuild: BuildRecord? { builds.first }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerSection
                statsGrid
                quickGlanceSection
                moduleHealthSection
                trendSparkline
            }
            .padding(16)
        }
        .background(Color.surfacePrimary)
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                animateStats = true
            }
        }
    }

    // MARK: - Header

    private var headerSection: some View {
        VStack(spacing: 6) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("SwiftBuildProfiler")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.textPrimary)
                    Text("Build Analysis Dashboard")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(Color.textTertiary)
                }
                Spacer()
                if let build = latestBuild {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(build.scheme)
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Color.profilerCyan)
                        Text(build.date, style: .relative)
                            .font(.system(size: 11))
                            .foregroundStyle(Color.textTertiary)
                    }
                }
            }
        }
    }

    // MARK: - Stats Grid

    private var statsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            if let build = latestBuild {
                StatCard(
                    title: "Total Build Time",
                    value: analyzer.formattedDuration(build.totalDuration),
                    icon: "clock.fill",
                    color: .profilerCyan
                )
                .opacity(animateStats ? 1 : 0)
                .offset(y: animateStats ? 0 : 20)

                StatCard(
                    title: "Files Compiled",
                    value: "\(build.fileCount)",
                    icon: "doc.text.fill",
                    color: .profilerPurple
                )
                .opacity(animateStats ? 1 : 0)
                .offset(y: animateStats ? 0 : 20)
                .animation(.easeOut(duration: 0.6).delay(0.1), value: animateStats)

                StatCard(
                    title: "Modules",
                    value: "\(build.moduleCount)",
                    icon: "square.stack.3d.up.fill",
                    color: .profilerBlue
                )
                .opacity(animateStats ? 1 : 0)
                .offset(y: animateStats ? 0 : 20)
                .animation(.easeOut(duration: 0.6).delay(0.2), value: animateStats)

                StatCard(
                    title: "Potential Savings",
                    value: "-\(analyzer.formattedDurationShort(build.potentialSavings))",
                    icon: "bolt.fill",
                    color: .profilerGreen,
                    trend: analyzer.isTrendIncreasing ? "Increasing" : "Stable",
                    trendPositive: !analyzer.isTrendIncreasing
                )
                .opacity(animateStats ? 1 : 0)
                .offset(y: animateStats ? 0 : 20)
                .animation(.easeOut(duration: 0.6).delay(0.3), value: animateStats)
            }
        }
    }

    // MARK: - Quick Glance (Top 5 Files)

    private var quickGlanceSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Slowest Files", icon: "tortoise.fill", subtitle: "Top 5")

            let topFiles = Array(allFiles.prefix(5))
            ForEach(Array(topFiles.enumerated()), id: \.element.id) { index, file in
                HStack(spacing: 12) {
                    Text("#\(index + 1)")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.textTertiary)
                        .frame(width: 28)

                    VStack(alignment: .leading, spacing: 4) {
                        Text(file.fileName)
                            .font(.system(size: 13, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Color.profilerCyan)
                        AnimatedProgressBar(
                            progress: file.percentageOfBuild / 15.0,
                            color: progressColor(for: file.percentageOfBuild)
                        )
                    }

                    Spacer()

                    VStack(alignment: .trailing, spacing: 2) {
                        Text(String(format: "%.1fs", file.compileTime))
                            .font(.system(size: 14, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color.textPrimary)
                        Text(String(format: "%.1f%%", file.percentageOfBuild))
                            .font(.system(size: 11))
                            .foregroundStyle(Color.textTertiary)
                    }
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                .glassCard(cornerRadius: 10)
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Module Health

    private var moduleHealthSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Module Health", icon: "square.stack.3d.up.fill")

            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 10) {
                ForEach(Array(allModules.prefix(8)), id: \.id) { module in
                    VStack(spacing: 8) {
                        Text(module.moduleName)
                            .font(.system(size: 12, weight: .bold))
                            .foregroundStyle(Color.textPrimary)
                        Text(String(format: "%.0fs", module.totalCompileTime))
                            .font(.system(size: 18, weight: .bold, design: .monospaced))
                            .foregroundStyle(moduleColor(for: module.status))
                        Text("\(module.fileCount) files")
                            .font(.system(size: 10))
                            .foregroundStyle(Color.textTertiary)
                        ModuleStatusBadge(status: module.status)
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity)
                    .glassCard(cornerRadius: 12)
                }
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Trend Sparkline

    private var trendSparkline: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Build Time Trend",
                icon: "chart.xyaxis.line",
                subtitle: "Last 30 days"
            )

            let actualPoints = analyzer.trendData.filter { !$0.predicted }

            if !actualPoints.isEmpty {
                Chart {
                    ForEach(actualPoints) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Time", point.buildTime)
                        )
                        .foregroundStyle(Color.profilerCyan.opacity(0.8))
                        .lineStyle(StrokeStyle(lineWidth: 2))

                        AreaMark(
                            x: .value("Date", point.date),
                            y: .value("Time", point.buildTime)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.profilerCyan.opacity(0.2), .clear],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    }

                    if let avgPoints = actualPoints.compactMap({ p -> TrendPoint? in
                        guard let avg = p.movingAverage else { return nil }
                        return TrendPoint(date: p.date, buildTime: avg, movingAverage: avg, predicted: false)
                    }) as [TrendPoint]?, !avgPoints.isEmpty {
                        ForEach(avgPoints) { point in
                            LineMark(
                                x: .value("Date", point.date),
                                y: .value("Avg", point.buildTime)
                            )
                            .foregroundStyle(Color.profilerOrange.opacity(0.6))
                            .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [5, 3]))
                        }
                    }
                }
                .frame(height: 160)
                .chartYAxis {
                    AxisMarks(position: .leading) {
                        AxisValueLabel()
                            .foregroundStyle(Color.textTertiary)
                        AxisGridLine()
                            .foregroundStyle(Color.white.opacity(0.05))
                    }
                }
                .chartXAxis {
                    AxisMarks {
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                            .foregroundStyle(Color.textTertiary)
                    }
                }
            }

            HStack(spacing: 16) {
                Label("Build Time", systemImage: "circle.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.profilerCyan)
                Label("7-day Avg", systemImage: "circle.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.profilerOrange)
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Helpers

    private func progressColor(for percentage: Double) -> Color {
        if percentage > 10 { return .profilerRed }
        if percentage > 5 { return .profilerOrange }
        return .profilerCyan
    }

    private func moduleColor(for status: ModuleStatus) -> Color {
        switch status {
        case .fast: return .profilerGreen
        case .acceptable: return .profilerCyan
        case .needsOptimization: return .profilerOrange
        case .tooComplex: return .profilerRed
        }
    }
}
