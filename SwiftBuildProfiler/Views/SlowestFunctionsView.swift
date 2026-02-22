//
//  SlowestFunctionsView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData

struct SlowestFunctionsView: View {
    @Query(sort: \FunctionProfile.compileTime, order: .reverse) var functions: [FunctionProfile]

    @State private var selectedSeverities: Set<WarningSeverity> = [.critical, .warning, .info]
    @State private var searchText = ""

    private var filteredFunctions: [FunctionProfile] {
        var result = functions

        if !searchText.isEmpty {
            result = result.filter {
                $0.functionName.localizedCaseInsensitiveContains(searchText) ||
                $0.fileName.localizedCaseInsensitiveContains(searchText)
            }
        }

        result = result.filter { selectedSeverities.contains($0.severity) }
        return result
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                SectionHeader(
                    title: "Yavaş Fonksiyonlar",
                    icon: "flame.fill",
                    subtitle: "\(filteredFunctions.count) fonksiyon tespit edildi"
                )

                // Search
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.textTertiary)
                    TextField("Fonksiyon veya dosya ara...", text: $searchText)
                        .font(.system(size: 14))
                        .foregroundStyle(Color.textPrimary)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.never)
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.system(size: 14))
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                }
                .padding(12)
                .background(Color.white.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.surfaceBorder, lineWidth: 1))

                // Severity filter
                HStack(spacing: 8) {
                    severityToggle(.critical, "Critical", Color.profilerRed)
                    severityToggle(.warning, "Warning", Color.profilerOrange)
                    severityToggle(.info, "Info", Color.profilerCyan)
                }

                // Function cards
                ForEach(Array(filteredFunctions.enumerated()), id: \.element.id) { index, func_ in
                    functionCard(func_, rank: index + 1)
                }
            }
            .padding(16)
        }
        .background(Color.surfacePrimary)
    }

    @ViewBuilder
    private func severityToggle(_ severity: WarningSeverity, _ label: String, _ color: Color) -> some View {
        let isSelected = selectedSeverities.contains(severity)
        Button {
            withAnimation(.spring(response: 0.25)) {
                if isSelected {
                    selectedSeverities.remove(severity)
                } else {
                    selectedSeverities.insert(severity)
                }
            }
        } label: {
            HStack(spacing: 4) {
                Circle()
                    .fill(color)
                    .frame(width: 6, height: 6)
                Text(label)
                    .font(.system(size: 12, weight: .semibold))
            }
            .foregroundStyle(isSelected ? .white : Color.textTertiary)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? color.opacity(0.25) : Color.white.opacity(0.04))
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func functionCard(_ func_: FunctionProfile, rank: Int) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Text("#\(rank)")
                    .font(.system(size: 12, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.textTertiary)

                Text(func_.functionName)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.profilerCyan)

                Spacer()

                Text(String(format: "%.1fs", func_.compileTime))
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.textPrimary)

                SeverityBadge(severity: func_.severity)
            }

            // File
            HStack(spacing: 6) {
                Image(systemName: "doc.text")
                    .font(.system(size: 11))
                Text(func_.fileName)
                    .font(.system(size: 12, design: .monospaced))
            }
            .foregroundStyle(Color.textTertiary)

            // Warning
            HStack(spacing: 8) {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(severityColor(func_.severity))
                Text(func_.warningType.rawValue)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(severityColor(func_.severity))
            }
            .padding(8)
            .background(severityColor(func_.severity).opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            // Suggestion
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lightbulb.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.profilerYellow)
                    .padding(.top, 2)
                Text(func_.suggestion)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(10)
            .background(Color.profilerYellow.opacity(0.05))
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.profilerYellow.opacity(0.15), lineWidth: 1)
            )
        }
        .padding(16)
        .glassCard(cornerRadius: 14)
    }

    private func severityColor(_ severity: WarningSeverity) -> Color {
        switch severity {
        case .critical: return .profilerRed
        case .warning: return .profilerOrange
        case .info: return .profilerCyan
        }
    }
}
