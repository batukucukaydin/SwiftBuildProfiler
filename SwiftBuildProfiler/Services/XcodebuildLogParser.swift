//
//  XcodebuildLogParser.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import Foundation

/// Parses xcodebuild output and `.xcactivitylog` files to extract
/// per-file compile times, function-level warnings, and module info.
struct XcodebuildLogParser {

    // MARK: - Parsed Results

    struct ParsedBuild {
        var totalDuration: Double = 0
        var files: [ParsedFile] = []
        var functions: [ParsedFunction] = []
        var modules: [String: [ParsedFile]] = [:]
        var scheme: String = "Unknown"
    }

    struct ParsedFile {
        let fileName: String
        let filePath: String
        let compileTime: Double // seconds
        let module: String
    }

    struct ParsedFunction {
        let functionName: String
        let fileName: String
        let compileTime: Double // ms
        let warningType: WarningType
    }

    // MARK: - Parse Raw Log

    /// Parse raw xcodebuild output text
    static func parseRawLog(_ logContent: String) -> ParsedBuild {
        var result = ParsedBuild()

        let lines = logContent.components(separatedBy: .newlines)

        for line in lines {
            // Extract scheme
            if line.contains("Build target") || line.contains("=== BUILD TARGET") {
                if let schemeName = extractScheme(from: line) {
                    result.scheme = schemeName
                }
            }

            // Parse CompileSwift timing lines
            // Format: "X.XXXs CompileSwift normal ... /path/to/File.swift"
            if let file = parseCompileSwiftLine(line) {
                result.files.append(file)
                result.modules[file.module, default: []].append(file)
            }

            // Parse function body warnings
            // Format: "/path/File.swift:XX:XX: warning: instance method 'foo()' took Xms to type-check"
            if let function = parseFunctionWarning(line) {
                result.functions.append(function)
            }
        }

        result.totalDuration = result.files.reduce(0) { $0 + $1.compileTime }

        return result
    }

    // MARK: - Line Parsers

    private static func parseCompileSwiftLine(_ line: String) -> ParsedFile? {
        // Match lines like: "2.345s  /path/to/ModuleName/File.swift"
        // or from -debug-time-compilation: "  2.3456 seconds ... File.swift"
        let trimmed = line.trimmingCharacters(in: .whitespaces)

        // Pattern 1: "X.XXXs CompileSwift ... /path/File.swift"
        if let match = trimmed.range(of: #"^(\d+\.?\d*)\s*s\s+.*?(/\S+\.swift)"#, options: .regularExpression) {
            let matched = String(trimmed[match])
            return extractFileFromTimingLine(matched)
        }

        // Pattern 2: xcodebuild -showBuildTimingSummary output
        // "CompileSwift normal x86_64 /path/to/File.swift (in target 'ModuleName')"
        if trimmed.contains("CompileSwift") && trimmed.hasSuffix(".swift)") || trimmed.contains(".swift (in target") {
            return extractFileFromBuildSummary(trimmed)
        }

        return nil
    }

    private static func extractFileFromTimingLine(_ line: String) -> ParsedFile? {
        // Extract duration
        guard let durationEnd = line.firstIndex(of: "s") else { return nil }
        let durationStr = String(line[line.startIndex..<durationEnd])
        guard let duration = Double(durationStr.trimmingCharacters(in: .whitespaces)) else { return nil }

        // Extract file path
        if let pathRange = line.range(of: #"/\S+\.swift"#, options: .regularExpression) {
            let filePath = String(line[pathRange])
            let fileName = (filePath as NSString).lastPathComponent
            let module = extractModuleName(from: filePath)
            return ParsedFile(fileName: fileName, filePath: filePath, compileTime: duration, module: module)
        }

        return nil
    }

    private static func extractFileFromBuildSummary(_ line: String) -> ParsedFile? {
        // Extract file path
        guard let pathRange = line.range(of: #"/\S+\.swift"#, options: .regularExpression) else { return nil }
        let filePath = String(line[pathRange])
        let fileName = (filePath as NSString).lastPathComponent

        // Extract module from "(in target 'X')"
        var module = "Unknown"
        if let targetRange = line.range(of: #"in target '([^']+)'"#, options: .regularExpression) {
            let targetStr = String(line[targetRange])
            module = targetStr
                .replacingOccurrences(of: "in target '", with: "")
                .replacingOccurrences(of: "'", with: "")
        }

        // Duration not in this line format - we get it from timing summary
        return ParsedFile(fileName: fileName, filePath: filePath, compileTime: 0, module: module)
    }

    private static func parseFunctionWarning(_ line: String) -> ParsedFunction? {
        // Pattern: "/path/File.swift:XX:XX: warning: ... 'funcName()' took XXXms to type-check"
        guard line.contains("warning:") && line.contains("took") && line.contains("ms") else {
            return nil
        }

        // Extract file name
        let components = line.components(separatedBy: ":")
        guard components.count >= 4 else { return nil }
        let filePath = components[0]
        let fileName = (filePath as NSString).lastPathComponent

        // Extract function name
        var functionName = "unknown()"
        if let funcRange = line.range(of: #"'([^']+\([^)]*\))'"#, options: .regularExpression) {
            functionName = String(line[funcRange])
                .replacingOccurrences(of: "'", with: "")
        }

        // Extract time in ms
        var compileTime: Double = 0
        if let timeRange = line.range(of: #"(\d+)ms"#, options: .regularExpression) {
            let timeStr = String(line[timeRange]).replacingOccurrences(of: "ms", with: "")
            compileTime = (Double(timeStr) ?? 0) / 1000.0 // convert to seconds
        }

        // Determine warning type
        let warningType: WarningType
        if line.contains("type-check") {
            warningType = .complexExpression
        } else if line.contains("function body") {
            warningType = .longFunctionBody
        } else if line.contains("closure") {
            warningType = .excessiveClosures
        } else {
            warningType = .longFunctionBody
        }

        return ParsedFunction(
            functionName: functionName,
            fileName: fileName,
            compileTime: compileTime,
            warningType: warningType
        )
    }

    private static func extractScheme(from line: String) -> String? {
        // "=== BUILD TARGET ModuleName FROM ..."
        if let range = line.range(of: #"BUILD TARGET (\S+)"#, options: .regularExpression) {
            return String(line[range])
                .replacingOccurrences(of: "BUILD TARGET ", with: "")
        }
        // "Build target ModuleName"
        if line.hasPrefix("Build target ") {
            return line.replacingOccurrences(of: "Build target ", with: "")
                .trimmingCharacters(in: .whitespaces)
        }
        return nil
    }

    private static func extractModuleName(from filePath: String) -> String {
        let components = filePath.components(separatedBy: "/")
        // Try to find module from Sources/ModuleName/ pattern
        if let sourcesIdx = components.firstIndex(of: "Sources"),
           sourcesIdx + 1 < components.count {
            return components[sourcesIdx + 1]
        }
        // Fallback: use parent directory name
        if components.count >= 2 {
            return components[components.count - 2]
        }
        return "Unknown"
    }

    // MARK: - Parse xcactivitylog (gzip)

    /// Parse result containing SwiftData model objects
    struct ActivityLogResult {
        let totalDuration: Double
        let scheme: String
        let fileProfiles: [FileProfile]
        let functionProfiles: [FunctionProfile]
        let moduleProfiles: [ModuleProfile]
    }

    /// Parse an `.xcactivitylog` file and return SwiftData model objects
    static func parseActivityLog(at url: URL) -> ActivityLogResult? {
        guard let parsed = parseXcactivityLog(at: url) else { return nil }
        return convertToModels(parsed)
    }

    /// Parse an `.xcactivitylog` file (which is gzip-compressed)
    static func parseXcactivityLog(at url: URL) -> ParsedBuild? {
        guard let data = try? Data(contentsOf: url) else { return nil }

        // xcactivitylog files are gzip compressed
        guard let decompressed = try? decompressGzip(data) else { return nil }
        guard let logContent = String(data: decompressed, encoding: .utf8) else { return nil }

        return parseRawLog(logContent)
    }

    /// Convert ParsedBuild to SwiftData model objects
    private static func convertToModels(_ parsed: ParsedBuild) -> ActivityLogResult {
        let fileProfiles = parsed.files.map { file in
            FileProfile(
                fileName: file.fileName,
                filePath: file.filePath,
                compileTime: file.compileTime,
                complexityScore: min(10, max(1, Int(file.compileTime / 3.0) + 1)),
                percentageOfBuild: parsed.totalDuration > 0 ? (file.compileTime / parsed.totalDuration) * 100 : 0
            )
        }

        let functionProfiles = parsed.functions.map { fn in
            FunctionProfile(
                functionName: fn.functionName,
                fileName: fn.fileName,
                compileTime: fn.compileTime,
                warningType: fn.warningType,
                severity: fn.compileTime > 5 ? .critical : (fn.compileTime > 2 ? .warning : .info),
                suggestion: "Consider simplifying this function to reduce type-check time"
            )
        }

        var moduleProfiles: [ModuleProfile] = []
        for (name, files) in parsed.modules {
            let totalTime = files.reduce(0) { $0 + $1.compileTime }
            let status: ModuleStatus = totalTime > 60 ? .tooComplex :
                                       totalTime > 30 ? .needsOptimization :
                                       totalTime > 10 ? .acceptable : .fast
            moduleProfiles.append(ModuleProfile(
                moduleName: name,
                totalCompileTime: totalTime,
                fileCount: files.count,
                averageFileTime: totalTime / Double(max(1, files.count)),
                status: status
            ))
        }

        return ActivityLogResult(
            totalDuration: parsed.totalDuration,
            scheme: parsed.scheme,
            fileProfiles: fileProfiles,
            functionProfiles: functionProfiles,
            moduleProfiles: moduleProfiles
        )
    }

    private static func decompressGzip(_ data: Data) -> Data? {
        // Use Foundation's built-in decompression
        guard data.count > 2 else { return nil }

        // Check gzip magic number
        let magic = data.prefix(2)
        guard magic[magic.startIndex] == 0x1f && magic[magic.index(after: magic.startIndex)] == 0x8b else {
            // Not gzip, return as-is
            return data
        }

        // Use NSData's decompression
        do {
            let decompressed = try (data as NSData).decompressed(using: .zlib)
            return decompressed as Data
        } catch {
            return nil
        }
    }
}

