//
//  TrendChartView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData
import Charts

struct TrendChartView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @Query(sort: \BuildRecord.date, order: .reverse) var builds: [BuildRecord]

    @State private var selectedRange: TimeRange = .thirtyDays

    enum TimeRange: String, CaseIterable {
        case sevenDays = "7d"
        case thirtyDays = "30d"
        case ninetyDays = "90d"
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                SectionHeader(
                    title: "Build Time Trend",
                    icon: "chart.xyaxis.line",
                    subtitle: "\(builds.count) builds recorded"
                )

                // Range Picker
                rangePicker

                // Main Chart
                mainChart

                // Stats Cards
                statsRow

                // Prediction Section
                predictionSection

                // Build History Table
                buildHistorySection
            }
            .padding(24)
        }
        .background(Color.surfacePrimary)
    }

    // MARK: - Range Picker

    private var rangePicker: some View {
        HStack(spacing: 4) {
            ForEach(TimeRange.allCases, id: \.self) { range in
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        selectedRange = range
                    }
                } label: {
                    Text(range.rawValue)
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(selectedRange == range ? .white : .textTertiary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 6)
                        .background(selectedRange == range ? Color.profilerCyan.opacity(0.25) : Color.clear)
                        .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.surfaceCard)
        .clipShape(Capsule())
    }

    // MARK: - Main Chart

    private var mainChart: some View {
        VStack(alignment: .leading, spacing: 12) {
            let actualPoints = analyzer.trendData.filter { !$0.predicted }
            let predictedPoints = analyzer.trendData.filter { $0.predicted }

            if !actualPoints.isEmpty {
                Chart {
                    // Actual build times
                    ForEach(actualPoints) { point in
                        AreaMark(
                            x: .value("Date", point.date),
                            y: .value("Time", point.buildTime)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.profilerCyan.opacity(0.3), .profilerCyan.opacity(0.02)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)

                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Time", point.buildTime)
                        )
                        .foregroundStyle(Color.profilerCyan)
                        .lineStyle(StrokeStyle(lineWidth: 2.5))
                        .interpolationMethod(.catmullRom)

                        PointMark(
                            x: .value("Date", point.date),
                            y: .value("Time", point.buildTime)
                        )
                        .foregroundStyle(Color.profilerCyan)
                        .symbolSize(20)
                    }

                    // Moving average
                    let avgPoints = actualPoints.compactMap { p -> (Date, Double)? in
                        guard let avg = p.movingAverage else { return nil }
                        return (p.date, avg)
                    }
                    ForEach(Array(avgPoints.enumerated()), id: \.offset) { _, point in
                        LineMark(
                            x: .value("Date", point.0),
                            y: .value("Avg", point.1)
                        )
                        .foregroundStyle(Color.profilerOrange)
                        .lineStyle(StrokeStyle(lineWidth: 2, dash: [6, 4]))
                        .interpolationMethod(.catmullRom)
                    }

                    // Prediction
                    ForEach(predictedPoints) { point in
                        LineMark(
                            x: .value("Date", point.date),
                            y: .value("Time", point.buildTime)
                        )
                        .foregroundStyle(Color.profilerRed.opacity(0.5))
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 3]))
                        .interpolationMethod(.catmullRom)
                    }
                }
                .frame(height: 280)
                .chartYAxis {
                    AxisMarks(position: .leading) { value in
                        AxisValueLabel {
                            if let seconds = value.as(Double.self) {
                                Text(analyzer.formattedDurationShort(seconds))
                                    .font(.system(size: 10))
                                    .foregroundStyle(Color.textTertiary)
                            }
                        }
                        AxisGridLine()
                            .foregroundStyle(Color.white.opacity(0.05))
                    }
                }
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day, count: 5)) {
                        AxisValueLabel(format: .dateTime.day().month(.abbreviated))
                            .foregroundStyle(Color.textTertiary)
                    }
                }

                // Legend
                HStack(spacing: 20) {
                    legendItem(color: .profilerCyan, label: "Build Time")
                    legendItem(color: .profilerOrange, label: "7-day Average", dashed: true)
                    legendItem(color: .profilerRed.opacity(0.5), label: "Prediction", dashed: true)
                }
                .padding(.top, 8)
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Stats Row

    private var statsRow: some View {
        HStack(spacing: 14) {
            let avgTime = builds.isEmpty ? 0 : builds.map(\.totalDuration).reduce(0, +) / Double(builds.count)
            let minTime = builds.map(\.totalDuration).min() ?? 0
            let maxTime = builds.map(\.totalDuration).max() ?? 0

            StatCard(
                title: "Average",
                value: analyzer.formattedDuration(avgTime),
                icon: "chart.bar.fill",
                color: .profilerCyan
            )

            StatCard(
                title: "Fastest",
                value: analyzer.formattedDuration(minTime),
                icon: "hare.fill",
                color: .profilerGreen
            )

            StatCard(
                title: "Slowest",
                value: analyzer.formattedDuration(maxTime),
                icon: "tortoise.fill",
                color: .profilerRed
            )

            StatCard(
                title: "Weekly Change",
                value: (analyzer.weeklyChange >= 0 ? "+" : "") + analyzer.formattedDurationShort(analyzer.weeklyChange),
                icon: analyzer.weeklyChange >= 0 ? "arrow.up.right" : "arrow.down.right",
                color: analyzer.weeklyChange > 5 ? .profilerRed : .profilerGreen
            )
        }
    }

    // MARK: - Prediction

    private var predictionSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            SectionHeader(title: "Prediction", icon: "wand.and.stars")

            let currentAvg = builds.prefix(7).map(\.totalDuration).reduce(0, +) / max(1, Double(min(7, builds.count)))
            let predictedIn6m = currentAvg + analyzer.weeklyChange * 26

            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text("At current rate, build will be")
                        .font(.system(size: 13))
                        .foregroundStyle(Color.textSecondary)
                    Text(analyzer.formattedDuration(predictedIn6m))
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundStyle(predictedIn6m > 600 ? Color.profilerRed : .profilerOrange)
                    Text("in 6 months")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.textTertiary)
                }

                Spacer()

                if analyzer.isTrendIncreasing {
                    VStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 28))
                            .foregroundStyle(Color.profilerRed)
                        Text("Build time increasing!")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundStyle(Color.profilerRed)
                    }
                }
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Build History

    private var buildHistorySection: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(title: "Recent Builds", icon: "clock.arrow.circlepath")

            ForEach(Array(builds.prefix(10).enumerated()), id: \.element.id) { index, build in
                HStack {
                    Text(build.date, style: .date)
                        .font(.system(size: 12))
                        .foregroundStyle(Color.textSecondary)
                    Spacer()
                    Text(build.scheme)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(Color.textTertiary)
                    Spacer()
                    Text(analyzer.formattedDuration(build.totalDuration))
                        .font(.system(size: 13, weight: .semibold, design: .monospaced))
                        .foregroundStyle(buildTimeColor(build.totalDuration))
                }
                .padding(.vertical, 8)
                .padding(.horizontal, 12)
                if index < min(9, builds.count - 1) {
                    Divider().overlay(Color.surfaceBorder)
                }
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Helpers

    @ViewBuilder
    private func legendItem(color: Color, label: String, dashed: Bool = false) -> some View {
        HStack(spacing: 6) {
            if dashed {
                Rectangle()
                    .fill(color)
                    .frame(width: 16, height: 2)
                    .overlay(
                        Rectangle()
                            .stroke(style: StrokeStyle(lineWidth: 2, dash: [3, 2]))
                            .foregroundStyle(color)
                    )
            } else {
                Circle()
                    .fill(color)
                    .frame(width: 8, height: 8)
            }
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(Color.textTertiary)
        }
    }

    private func buildTimeColor(_ seconds: Double) -> Color {
        if seconds > 300 { return .profilerRed }
        if seconds > 250 { return .profilerOrange }
        return .profilerGreen
    }
}
