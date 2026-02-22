//
//  Models.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import Foundation
import SwiftData

// MARK: - Build Record

@Model
final class BuildRecord {
    var id: UUID
    var date: Date
    var totalDuration: Double // seconds
    var scheme: String
    var fileCount: Int
    var moduleCount: Int
    var potentialSavings: Double // seconds

    @Relationship(deleteRule: .cascade) var fileProfiles: [FileProfile]
    @Relationship(deleteRule: .cascade) var functionProfiles: [FunctionProfile]
    @Relationship(deleteRule: .cascade) var moduleProfiles: [ModuleProfile]
    @Relationship(deleteRule: .cascade) var suggestions: [OptimizationSuggestion]

    init(
        date: Date = .now,
        totalDuration: Double,
        scheme: String,
        fileCount: Int = 0,
        moduleCount: Int = 0,
        potentialSavings: Double = 0
    ) {
        self.id = UUID()
        self.date = date
        self.totalDuration = totalDuration
        self.scheme = scheme
        self.fileCount = fileCount
        self.moduleCount = moduleCount
        self.potentialSavings = potentialSavings
        self.fileProfiles = []
        self.functionProfiles = []
        self.moduleProfiles = []
        self.suggestions = []
    }
}

// MARK: - File Profile

@Model
final class FileProfile {
    var id: UUID
    var fileName: String
    var filePath: String
    var compileTime: Double // seconds
    var lineCount: Int
    var complexityScore: Int // 1-10
    var percentageOfBuild: Double
    var lastAuthor: String
    var lastCommitMessage: String
    var lastCommitDate: Date?
    var compileTimeChange: Double // positive = slower
    var isPinned: Bool

    var buildRecord: BuildRecord?

    init(
        fileName: String,
        filePath: String = "",
        compileTime: Double,
        lineCount: Int = 0,
        complexityScore: Int = 5,
        percentageOfBuild: Double = 0,
        lastAuthor: String = "Unknown",
        lastCommitMessage: String = "",
        lastCommitDate: Date? = nil,
        compileTimeChange: Double = 0,
        isPinned: Bool = false
    ) {
        self.id = UUID()
        self.fileName = fileName
        self.filePath = filePath
        self.compileTime = compileTime
        self.lineCount = lineCount
        self.complexityScore = complexityScore
        self.percentageOfBuild = percentageOfBuild
        self.lastAuthor = lastAuthor
        self.lastCommitMessage = lastCommitMessage
        self.lastCommitDate = lastCommitDate
        self.compileTimeChange = compileTimeChange
        self.isPinned = isPinned
    }
}

// MARK: - Function Profile

enum WarningSeverity: Int, Codable {
    case info = 0
    case warning = 1
    case critical = 2

    var label: String {
        switch self {
        case .info: return "Info"
        case .warning: return "Warning"
        case .critical: return "Critical"
        }
    }
}

enum WarningType: String, Codable {
    case complexExpression = "Complex expression (type checking)"
    case overloadedOperator = "Overloaded operator"
    case longFunctionBody = "Long function body"
    case excessiveClosures = "Excessive nested closures"
    case genericConstraints = "Complex generic constraints"
    case stringInterpolation = "Heavy string interpolation"
}

@Model
final class FunctionProfile {
    var id: UUID
    var functionName: String
    var fileName: String
    var compileTime: Double
    var warningTypeRaw: String
    var severityRaw: Int
    var suggestion: String

    var buildRecord: BuildRecord?

    var warningType: WarningType {
        WarningType(rawValue: warningTypeRaw) ?? .longFunctionBody
    }

    var severity: WarningSeverity {
        WarningSeverity(rawValue: severityRaw) ?? .warning
    }

    init(
        functionName: String,
        fileName: String,
        compileTime: Double,
        warningType: WarningType,
        severity: WarningSeverity,
        suggestion: String
    ) {
        self.id = UUID()
        self.functionName = functionName
        self.fileName = fileName
        self.compileTime = compileTime
        self.warningTypeRaw = warningType.rawValue
        self.severityRaw = severity.rawValue
        self.suggestion = suggestion
    }
}

// MARK: - Module Profile

enum ModuleStatus: String, Codable {
    case fast = "Fast"
    case acceptable = "Acceptable"
    case needsOptimization = "Needs Optimization"
    case tooComplex = "Too Complex"
}

@Model
final class ModuleProfile {
    var id: UUID
    var moduleName: String
    var totalCompileTime: Double
    var fileCount: Int
    var averageFileTime: Double
    var statusRaw: String

    var buildRecord: BuildRecord?

    var status: ModuleStatus {
        ModuleStatus(rawValue: statusRaw) ?? .acceptable
    }

    init(
        moduleName: String,
        totalCompileTime: Double,
        fileCount: Int,
        averageFileTime: Double = 0,
        status: ModuleStatus
    ) {
        self.id = UUID()
        self.moduleName = moduleName
        self.totalCompileTime = totalCompileTime
        self.fileCount = fileCount
        self.averageFileTime = averageFileTime
        self.statusRaw = status.rawValue
    }
}

// MARK: - Optimization Suggestion

enum OptimizationPriority: Int, Codable {
    case low = 0
    case medium = 1
    case high = 2

    var label: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
}

@Model
final class OptimizationSuggestion {
    var id: UUID
    var title: String
    var detail: String
    var estimatedSavings: Double // seconds
    var priorityRaw: Int
    var category: String
    var affectedFile: String

    var buildRecord: BuildRecord?

    var priority: OptimizationPriority {
        OptimizationPriority(rawValue: priorityRaw) ?? .medium
    }

    init(
        title: String,
        detail: String,
        estimatedSavings: Double,
        priority: OptimizationPriority,
        category: String = "General",
        affectedFile: String = ""
    ) {
        self.id = UUID()
        self.title = title
        self.detail = detail
        self.estimatedSavings = estimatedSavings
        self.priorityRaw = priority.rawValue
        self.category = category
        self.affectedFile = affectedFile
    }
}

// MARK: - Trend Data (Non-persisted, computed)

struct TrendPoint: Identifiable {
    let id = UUID()
    let date: Date
    let buildTime: Double
    let movingAverage: Double?
    let predicted: Bool
}
