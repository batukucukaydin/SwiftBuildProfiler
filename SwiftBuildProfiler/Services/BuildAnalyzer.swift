//
//  BuildAnalyzer.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import Foundation
import SwiftData
import Combine

/// Core analysis engine: ranks files/functions, calculates trends,
/// generates optimization suggestions, and integrates with git blame.
@MainActor
final class BuildAnalyzer: ObservableObject {

    @Published var latestBuild: BuildRecord?
    @Published var trendData: [TrendPoint] = []
    @Published var isAnalyzing: Bool = false

    private var modelContext: ModelContext?

    init() {}

    func configure(with context: ModelContext) {
        self.modelContext = context
        loadLatestBuild()
        calculateTrend()
    }

    // MARK: - Load Data

    func loadLatestBuild() {
        guard let context = modelContext else { return }
        var descriptor = FetchDescriptor<BuildRecord>(
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        latestBuild = try? context.fetch(descriptor).first
    }

    func allBuilds() -> [BuildRecord] {
        guard let context = modelContext else { return [] }
        let descriptor = FetchDescriptor<BuildRecord>(
            sortBy: [SortDescriptor(\.date, order: .forward)]
        )
        return (try? context.fetch(descriptor)) ?? []
    }

    // MARK: - Trend Calculation

    func calculateTrend() {
        let builds = allBuilds()
        guard builds.count >= 2 else {
            trendData = builds.map {
                TrendPoint(date: $0.date, buildTime: $0.totalDuration, movingAverage: nil, predicted: false)
            }
            return
        }

        var points: [TrendPoint] = []
        let windowSize = min(7, builds.count)

        for (i, build) in builds.enumerated() {
            // Calculate moving average
            let start = max(0, i - windowSize + 1)
            let window = builds[start...i]
            let avg = window.map(\.totalDuration).reduce(0, +) / Double(window.count)

            points.append(TrendPoint(
                date: build.date,
                buildTime: build.totalDuration,
                movingAverage: avg,
                predicted: false
            ))
        }

        // Add prediction points (simple linear regression)
        if builds.count >= 7 {
            let recentBuilds = Array(builds.suffix(14))
            let (slope, intercept) = linearRegression(
                x: recentBuilds.enumerated().map { Double($0.offset) },
                y: recentBuilds.map(\.totalDuration)
            )

            let calendar = Calendar.current
            let lastDate = builds.last!.date
            for day in 1...30 {
                guard let futureDate = calendar.date(byAdding: .day, value: day, to: lastDate) else { continue }
                let predictedTime = slope * Double(recentBuilds.count + day - 1) + intercept
                points.append(TrendPoint(
                    date: futureDate,
                    buildTime: predictedTime,
                    movingAverage: nil,
                    predicted: true
                ))
            }
        }

        trendData = points
    }

    // MARK: - Linear Regression

    private func linearRegression(x: [Double], y: [Double]) -> (slope: Double, intercept: Double) {
        let n = Double(x.count)
        guard n > 1 else { return (0, y.first ?? 0) }

        let sumX = x.reduce(0, +)
        let sumY = y.reduce(0, +)
        let sumXY = zip(x, y).map(*).reduce(0, +)
        let sumX2 = x.map { $0 * $0 }.reduce(0, +)

        let denominator = n * sumX2 - sumX * sumX
        guard denominator != 0 else { return (0, sumY / n) }

        let slope = (n * sumXY - sumX * sumY) / denominator
        let intercept = (sumY - slope * sumX) / n

        return (slope, intercept)
    }

    // MARK: - Git Blame Integration

    /// Git blame is not available on iOS (Process is macOS-only).
    /// Blame data is populated by DemoDataProvider or could be fetched
    /// from a CI server API in a future version.
    static func gitBlame(for filePath: String, in projectPath: String) async -> (author: String, message: String, date: Date?)? {
        // On iOS, blame data is pre-populated from build log import or CI API
        return nil
    }

    // MARK: - HTML Report

    func generateHTMLReport() -> String {
        guard let build = latestBuild else { return "<html><body>No build data</body></html>" }
        return HTMLReportGenerator.generate(for: build, trend: trendData)
    }

    // MARK: - Helpers

    var weeklyChange: Double {
        let builds = allBuilds()
        guard builds.count >= 7 else { return 0 }
        let recent = builds.suffix(7).map(\.totalDuration).reduce(0, +) / 7.0
        let previous: Double
        if builds.count >= 14 {
            let prevSlice = builds.suffix(14).prefix(7)
            previous = prevSlice.map(\.totalDuration).reduce(0, +) / 7.0
        } else {
            previous = builds.first?.totalDuration ?? recent
        }
        return recent - previous
    }

    var isTrendIncreasing: Bool {
        weeklyChange > 5
    }

    func formattedDuration(_ seconds: Double) -> String {
        let mins = Int(seconds) / 60
        let secs = Int(seconds) % 60
        if mins > 0 {
            return "\(mins)m \(secs)s"
        }
        return "\(secs)s"
    }

    func formattedDurationShort(_ seconds: Double) -> String {
        if seconds >= 60 {
            return String(format: "%.1fm", seconds / 60.0)
        }
        return String(format: "%.1fs", seconds)
    }
}
