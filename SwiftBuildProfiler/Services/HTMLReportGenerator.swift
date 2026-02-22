//
//  HTMLReportGenerator.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import Foundation

/// Generates a standalone HTML report with embedded CSS and charts.
struct HTMLReportGenerator {

    static func generate(for build: BuildRecord, trend: [TrendPoint]) -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short

        let files = (build.fileProfiles).sorted { $0.compileTime > $1.compileTime }
        let functions = (build.functionProfiles).sorted { $0.compileTime > $1.compileTime }
        let modules = (build.moduleProfiles).sorted { $0.totalCompileTime > $1.totalCompileTime }
        let suggestions = (build.suggestions).sorted { $0.estimatedSavings > $1.estimatedSavings }
        let totalSavings = suggestions.reduce(0) { $0 + $1.estimatedSavings }

        let fileRows = files.prefix(15).enumerated().map { i, f in
            let pct = String(format: "%.1f", f.percentageOfBuild)
            let barWidth = Int(min(100, f.percentageOfBuild * 3))
            return """
            <tr>
                <td>\(i + 1)</td>
                <td class="file-name">\(f.fileName)</td>
                <td>\(String(format: "%.1f", f.compileTime))s</td>
                <td><div class="bar" style="width:\(barWidth)%">\(pct)%</div></td>
                <td>\(f.lastAuthor)</td>
            </tr>
            """
        }.joined(separator: "\n")

        let functionRows = functions.prefix(10).enumerated().map { i, f in
            let severityClass = f.severity == .critical ? "critical" : f.severity == .warning ? "warning" : "info"
            return """
            <tr>
                <td>\(i + 1)</td>
                <td class="func-name">\(f.functionName)</td>
                <td>\(f.fileName)</td>
                <td>\(String(format: "%.1f", f.compileTime))s</td>
                <td><span class="badge \(severityClass)">\(f.severity.label)</span></td>
                <td>\(f.suggestion)</td>
            </tr>
            """
        }.joined(separator: "\n")

        let moduleCards = modules.map { m in
            let statusClass: String
            switch m.status {
            case .fast: statusClass = "fast"
            case .acceptable: statusClass = "acceptable"
            case .needsOptimization: statusClass = "needs-opt"
            case .tooComplex: statusClass = "too-complex"
            }
            return """
            <div class="module-card \(statusClass)">
                <h4>\(m.moduleName)</h4>
                <div class="module-time">\(String(format: "%.0f", m.totalCompileTime))s</div>
                <div class="module-files">\(m.fileCount) files</div>
                <div class="module-status">\(m.statusRaw)</div>
            </div>
            """
        }.joined(separator: "\n")

        let suggestionCards = suggestions.map { s in
            let priorityClass = s.priority == .high ? "high" : s.priority == .medium ? "medium" : "low"
            return """
            <div class="suggestion-card \(priorityClass)">
                <div class="suggestion-header">
                    <span class="badge \(priorityClass)">\(s.priority.label)</span>
                    <span class="savings">-\(String(format: "%.1f", s.estimatedSavings))s</span>
                </div>
                <h4>\(s.title)</h4>
                <p>\(s.detail)</p>
                <div class="affected">\(s.affectedFile)</div>
            </div>
            """
        }.joined(separator: "\n")

        let trendLabels = trend.filter { !$0.predicted }.map { "'\(dateFormatter.string(from: $0.date))'" }.joined(separator: ",")
        let trendValues = trend.filter { !$0.predicted }.map { String(format: "%.1f", $0.buildTime) }.joined(separator: ",")

        let mins = Int(build.totalDuration) / 60
        let secs = Int(build.totalDuration) % 60

        return """
        <!DOCTYPE html>
        <html lang="en">
        <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>SwiftBuildProfiler Report - \(build.scheme)</title>
        <style>
            * { margin: 0; padding: 0; box-sizing: border-box; }
            body { font-family: -apple-system, BlinkMacSystemFont, 'SF Pro', sans-serif; background: #0a0a0f; color: #e0e0e0; padding: 2rem; }
            .container { max-width: 1200px; margin: 0 auto; }
            h1 { font-size: 2rem; color: #fff; margin-bottom: 0.5rem; }
            h2 { font-size: 1.4rem; color: #fff; margin: 2rem 0 1rem; padding-bottom: 0.5rem; border-bottom: 1px solid #333; }
            h3 { font-size: 1.1rem; color: #aaa; margin-bottom: 1rem; }
            .header { text-align: center; padding: 2rem 0; }
            .header .version { color: #666; font-size: 0.85rem; }
            .stats { display: grid; grid-template-columns: repeat(auto-fit, minmax(220px, 1fr)); gap: 1.5rem; margin: 2rem 0; }
            .stat-card { background: linear-gradient(135deg, #1a1a2e 0%, #16213e 100%); border-radius: 16px; padding: 1.5rem; border: 1px solid #333; }
            .stat-card .value { font-size: 2.2rem; font-weight: 700; color: #00d4ff; }
            .stat-card .label { color: #888; font-size: 0.85rem; margin-top: 0.25rem; }
            .stat-card.warning .value { color: #ff6b6b; }
            .stat-card.savings .value { color: #51cf66; }
            table { width: 100%; border-collapse: collapse; margin: 1rem 0; }
            th { text-align: left; padding: 0.75rem 1rem; color: #888; font-weight: 500; border-bottom: 1px solid #333; font-size: 0.85rem; text-transform: uppercase; }
            td { padding: 0.75rem 1rem; border-bottom: 1px solid #1a1a2e; }
            .file-name, .func-name { color: #00d4ff; font-family: 'SF Mono', monospace; font-size: 0.9rem; }
            .bar { background: linear-gradient(90deg, #00d4ff, #0051ff); height: 20px; border-radius: 4px; color: #fff; font-size: 0.75rem; line-height: 20px; padding: 0 8px; min-width: 40px; text-align: right; }
            .badge { padding: 2px 10px; border-radius: 12px; font-size: 0.75rem; font-weight: 600; }
            .badge.critical { background: #ff6b6b22; color: #ff6b6b; border: 1px solid #ff6b6b44; }
            .badge.warning { background: #ffa94d22; color: #ffa94d; border: 1px solid #ffa94d44; }
            .badge.info { background: #00d4ff22; color: #00d4ff; border: 1px solid #00d4ff44; }
            .badge.high { background: #ff6b6b22; color: #ff6b6b; border: 1px solid #ff6b6b44; }
            .badge.medium { background: #ffa94d22; color: #ffa94d; border: 1px solid #ffa94d44; }
            .badge.low { background: #51cf6622; color: #51cf66; border: 1px solid #51cf6644; }
            .modules { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 1rem; margin: 1rem 0; }
            .module-card { background: #1a1a2e; border-radius: 12px; padding: 1.25rem; border: 1px solid #333; text-align: center; }
            .module-card h4 { color: #fff; margin-bottom: 0.5rem; }
            .module-time { font-size: 1.5rem; font-weight: 700; color: #00d4ff; }
            .module-files { color: #888; font-size: 0.85rem; margin: 0.25rem 0; }
            .module-status { font-size: 0.8rem; margin-top: 0.5rem; padding: 2px 8px; border-radius: 8px; display: inline-block; }
            .module-card.fast .module-status { background: #51cf6622; color: #51cf66; }
            .module-card.acceptable .module-status { background: #00d4ff22; color: #00d4ff; }
            .module-card.needs-opt .module-status { background: #ffa94d22; color: #ffa94d; }
            .module-card.too-complex .module-status { background: #ff6b6b22; color: #ff6b6b; }
            .module-card.too-complex { border-color: #ff6b6b44; }
            .suggestions { display: grid; grid-template-columns: repeat(auto-fit, minmax(350px, 1fr)); gap: 1rem; margin: 1rem 0; }
            .suggestion-card { background: #1a1a2e; border-radius: 12px; padding: 1.25rem; border: 1px solid #333; }
            .suggestion-card h4 { color: #fff; margin: 0.75rem 0 0.5rem; }
            .suggestion-card p { color: #aaa; font-size: 0.9rem; line-height: 1.5; }
            .suggestion-header { display: flex; justify-content: space-between; align-items: center; }
            .savings { color: #51cf66; font-weight: 700; font-size: 1.1rem; }
            .affected { color: #666; font-size: 0.8rem; margin-top: 0.75rem; font-family: 'SF Mono', monospace; }
            .suggestion-card.high { border-left: 3px solid #ff6b6b; }
            .suggestion-card.medium { border-left: 3px solid #ffa94d; }
            .suggestion-card.low { border-left: 3px solid #51cf66; }
            .footer { text-align: center; color: #666; margin-top: 3rem; padding-top: 1rem; border-top: 1px solid #333; font-size: 0.85rem; }
        </style>
        </head>
        <body>
        <div class="container">
            <div class="header">
                <h1>SwiftBuildProfiler</h1>
                <div class="version">v1.0.0 &middot; \(dateFormatter.string(from: build.date))</div>
                <h3>Scheme: \(build.scheme)</h3>
            </div>

            <div class="stats">
                <div class="stat-card">
                    <div class="value">\(mins)m \(secs)s</div>
                    <div class="label">Total Build Time</div>
                </div>
                <div class="stat-card">
                    <div class="value">\(build.fileCount)</div>
                    <div class="label">Files Compiled</div>
                </div>
                <div class="stat-card">
                    <div class="value">\(build.moduleCount)</div>
                    <div class="label">Modules</div>
                </div>
                <div class="stat-card savings">
                    <div class="value">-\(String(format: "%.0f", totalSavings))s</div>
                    <div class="label">Potential Savings</div>
                </div>
            </div>

            <h2>Slowest Files (Top 15)</h2>
            <table>
                <tr><th>#</th><th>File</th><th>Time</th><th>% of Build</th><th>Last Author</th></tr>
                \(fileRows)
            </table>

            <h2>Slowest Functions</h2>
            <table>
                <tr><th>#</th><th>Function</th><th>File</th><th>Time</th><th>Severity</th><th>Suggestion</th></tr>
                \(functionRows)
            </table>

            <h2>Module Analysis</h2>
            <div class="modules">
                \(moduleCards)
            </div>

            <h2>Optimization Opportunities</h2>
            <div class="suggestions">
                \(suggestionCards)
            </div>

            <div class="footer">
                Generated by SwiftBuildProfiler v1.0.0 &middot; \(dateFormatter.string(from: Date()))
            </div>
        </div>
        </body>
        </html>
        """
    }
}
