//
//  DemoDataProvider.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import Foundation
import SwiftData

/// Generates realistic demo data simulating a large-scale iOS project build analysis.
struct DemoDataProvider {

    static func populateDemoData(in context: ModelContext) {
        // Check if data already exists
        let descriptor = FetchDescriptor<BuildRecord>()
        let existingCount = (try? context.fetchCount(descriptor)) ?? 0
        guard existingCount == 0 else { return }

        // Generate 30 days of historical builds
        let calendar = Calendar.current
        let now = Date()

        for dayOffset in (0..<30).reversed() {
            guard let buildDate = calendar.date(byAdding: .day, value: -dayOffset, to: now) else { continue }

            // Simulate gradually increasing build time (realistic trend)
            let baseDuration = 240.0 + Double(30 - dayOffset) * 1.2
            let noise = Double.random(in: -15...15)
            let totalDuration = baseDuration + noise

            let record = BuildRecord(
                date: buildDate,
                totalDuration: totalDuration,
                scheme: "TrendyolApp",
                fileCount: 847,
                moduleCount: 12,
                potentialSavings: 25.0 + Double.random(in: -5...5)
            )

            // Only add detailed profiles for the most recent build
            if dayOffset == 0 {
                addDetailedProfiles(to: record, context: context)
            }

            context.insert(record)
        }

        try? context.save()
    }

    private static func addDetailedProfiles(to record: BuildRecord, context: ModelContext) {
        // Slowest files (realistic names)
        let fileData: [(String, Double, Int, String, String, String)] = [
            ("ProductViewModel.swift", 47.2, 1840, "Core", "@johndoe", "Add discount calculation logic"),
            ("NetworkManager.swift", 32.8, 920, "Network", "@janedoe", "Refactor API client"),
            ("CheckoutViewController.swift", 28.1, 1560, "UI", "@bobdev", "Add payment validation"),
            ("CoreDataManager.swift", 21.9, 780, "Core", "@alicedev", "Schema migration v3"),
            ("ImageProcessor.swift", 19.4, 640, "Media", "@charliedev", "Add WebP support"),
            ("SearchEngine.swift", 16.7, 520, "Search", "@johndoe", "Implement fuzzy search"),
            ("CartManager.swift", 14.3, 480, "Core", "@janedoe", "Add multi-seller cart"),
            ("AnalyticsTracker.swift", 12.1, 390, "Analytics", "@bobdev", "Event batching"),
            ("DeepLinkRouter.swift", 10.8, 350, "Navigation", "@alicedev", "Universal links v2"),
            ("CacheManager.swift", 9.5, 310, "Core", "@charliedev", "LRU cache implementation"),
            ("UserProfileService.swift", 8.2, 280, "User", "@johndoe", "Add preferences sync"),
            ("PaymentGateway.swift", 7.6, 260, "Payment", "@janedoe", "3DS integration"),
            ("NotificationHandler.swift", 6.4, 220, "System", "@bobdev", "Rich notifications"),
            ("ABTestManager.swift", 5.1, 190, "Core", "@alicedev", "Multi-variant support"),
            ("ThemeManager.swift", 3.8, 150, "UI", "@charliedev", "Dynamic theme engine"),
        ]

        for (name, time, lines, module, author, commit) in fileData {
            let file = FileProfile(
                fileName: name,
                filePath: "/Sources/\(module)/\(name)",
                compileTime: time,
                lineCount: lines,
                complexityScore: min(10, Int(time / 5.0) + 1),
                percentageOfBuild: (time / record.totalDuration) * 100,
                lastAuthor: author,
                lastCommitMessage: commit,
                lastCommitDate: Date().addingTimeInterval(-Double.random(in: 86400...604800)),
                compileTimeChange: Double.random(in: -5...12)
            )
            file.buildRecord = record
            context.insert(file)
        }

        // Slowest functions
        let functionData: [(String, String, Double, WarningType, WarningSeverity, String)] = [
            ("calculateDiscounts()", "ProductViewModel.swift", 8.2,
             .complexExpression, .critical,
             "Break into smaller functions; the nested ternary chain forces exhaustive type checking"),
            ("buildRequest()", "NetworkManager.swift", 6.7,
             .overloadedOperator, .critical,
             "Use explicit function names instead of custom operators for URL building"),
            ("validatePayment()", "CheckoutViewController.swift", 5.4,
             .longFunctionBody, .warning,
             "Extract validation steps into separate methods; 200+ lines in single function"),
            ("processImage()", "ImageProcessor.swift", 4.8,
             .excessiveClosures, .warning,
             "Flatten nested completion handlers using async/await"),
            ("buildSearchQuery()", "SearchEngine.swift", 3.9,
             .genericConstraints, .warning,
             "Simplify generic constraints; use protocol composition instead"),
            ("trackEvent()", "AnalyticsTracker.swift", 3.2,
             .stringInterpolation, .info,
             "Pre-compute event strings instead of building them inline"),
            ("mergeCartItems()", "CartManager.swift", 2.8,
             .complexExpression, .info,
             "Use explicit type annotations on dictionary literals"),
            ("resolveDeepLink()", "DeepLinkRouter.swift", 2.1,
             .longFunctionBody, .info,
             "Split URL pattern matching into route handler objects"),
        ]

        for (name, file, time, warn, sev, suggestion) in functionData {
            let func_ = FunctionProfile(
                functionName: name,
                fileName: file,
                compileTime: time,
                warningType: warn,
                severity: sev,
                suggestion: suggestion
            )
            func_.buildRecord = record
            context.insert(func_)
        }

        // Module profiles
        let moduleData: [(String, Double, Int, ModuleStatus)] = [
            ("UI", 92.0, 186, .tooComplex),
            ("Core", 45.0, 124, .needsOptimization),
            ("Network", 38.0, 89, .acceptable),
            ("Media", 24.0, 45, .acceptable),
            ("Search", 18.0, 32, .acceptable),
            ("Analytics", 15.0, 28, .fast),
            ("Navigation", 12.0, 22, .fast),
            ("Payment", 10.0, 18, .fast),
            ("User", 9.0, 15, .fast),
            ("System", 8.0, 12, .fast),
            ("Cache", 6.0, 10, .fast),
            ("Config", 3.0, 8, .fast),
        ]

        for (name, time, files, status) in moduleData {
            let module = ModuleProfile(
                moduleName: name,
                totalCompileTime: time,
                fileCount: files,
                averageFileTime: time / Double(files),
                status: status
            )
            module.buildRecord = record
            context.insert(module)
        }

        // Optimization suggestions
        let suggestions: [(String, String, Double, OptimizationPriority, String, String)] = [
            ("Add @inline(__always) to hot paths",
             "Mark frequently-called small functions with @inline(__always) to eliminate call overhead. Focus on utility functions in Core module that are called >1000x per build.",
             12.0, .high, "Compiler Hints", "ProductViewModel.swift"),
            ("Split ProductViewModel",
             "This 1840-line file is the #1 bottleneck. Extract DiscountCalculator, PriceFormatter, and InventoryChecker into separate files to enable incremental compilation.",
             8.0, .high, "Architecture", "ProductViewModel.swift"),
            ("Remove unused imports",
             "47 files import UIKit but only use Foundation types. Unnecessary imports increase build graph complexity.",
             5.0, .medium, "Code Cleanup", "Multiple files"),
            ("Enable module stability",
             "Set BUILD_LIBRARY_FOR_DISTRIBUTION for the Core module to cache its compilation products across builds.",
             4.0, .medium, "Build Settings", "Core module"),
            ("Replace custom operators",
             "NetworkManager uses 6 custom operators for URL building. Replace with named functions to reduce type-checker load.",
             3.5, .medium, "Code Quality", "NetworkManager.swift"),
            ("Adopt async/await in ImageProcessor",
             "Nested completion handlers create complex closure types that slow type inference. Async/await flattens these for faster compilation.",
             2.5, .low, "Modernization", "ImageProcessor.swift"),
            ("Pre-compute analytics strings",
             "Event tracking builds strings with interpolation at each call site. Use a pre-computed EventDescriptor type instead.",
             1.5, .low, "Performance", "AnalyticsTracker.swift"),
        ]

        for (title, detail, savings, priority, category, file) in suggestions {
            let suggestion = OptimizationSuggestion(
                title: title,
                detail: detail,
                estimatedSavings: savings,
                priority: priority,
                category: category,
                affectedFile: file
            )
            suggestion.buildRecord = record
            context.insert(suggestion)
        }
    }
}
