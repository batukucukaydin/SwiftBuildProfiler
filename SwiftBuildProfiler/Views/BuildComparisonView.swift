//
//  BuildComparisonView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData

struct BuildComparisonView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @Query(sort: \BuildRecord.date, order: .reverse) var builds: [BuildRecord]

    @State private var buildA: BuildRecord?
    @State private var buildB: BuildRecord?

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                SectionHeader(
                    title: "Build Karşılaştırma",
                    icon: "arrow.left.arrow.right",
                    subtitle: "İki build arasındaki farkı gör"
                )

                // Build Selectors
                buildSelectors

                if let a = buildA, let b = buildB {
                    // Summary Cards
                    summaryCards(a: a, b: b)

                    // File Diff Table
                    fileDiffSection(a: a, b: b)
                } else {
                    emptyState
                }
            }
            .padding(16)
        }
        .background(Color.surfacePrimary)
        .onAppear {
            if builds.count >= 2 {
                buildA = builds[1] // Previous build
                buildB = builds[0] // Latest build
            }
        }
    }

    // MARK: - Build Selectors

    private var buildSelectors: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text("Eski Build")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.textTertiary)
                
                Menu {
                    ForEach(builds, id: \.id) { build in
                        Button {
                            buildA = build
                        } label: {
                            HStack {
                                Text(build.date, style: .date)
                                Text("—")
                                Text(analyzer.formattedDuration(build.totalDuration))
                            }
                        }
                    }
                } label: {
                    buildSelectorLabel(build: buildA, color: .profilerOrange)
                }
            }
            .frame(maxWidth: .infinity)

            Image(systemName: "arrow.right")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.textTertiary)

            VStack(alignment: .leading, spacing: 6) {
                Text("Yeni Build")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(Color.textTertiary)

                Menu {
                    ForEach(builds, id: \.id) { build in
                        Button {
                            buildB = build
                        } label: {
                            HStack {
                                Text(build.date, style: .date)
                                Text("—")
                                Text(analyzer.formattedDuration(build.totalDuration))
                            }
                        }
                    }
                } label: {
                    buildSelectorLabel(build: buildB, color: .profilerCyan)
                }
            }
            .frame(maxWidth: .infinity)
        }
        .padding(16)
        .glassCard()
    }

    @ViewBuilder
    private func buildSelectorLabel(build: BuildRecord?, color: Color) -> some View {
        HStack {
            if let build = build {
                VStack(alignment: .leading, spacing: 2) {
                    Text(build.date, style: .date)
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.textPrimary)
                    Text(analyzer.formattedDuration(build.totalDuration))
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(color)
                }
            } else {
                Text("Seçin...")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.textTertiary)
            }
            Spacer()
            Image(systemName: "chevron.up.chevron.down")
                .font(.system(size: 11))
                .foregroundStyle(Color.textTertiary)
        }
        .padding(12)
        .background(Color.white.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(color.opacity(0.2), lineWidth: 1)
        )
    }

    // MARK: - Summary Cards

    @ViewBuilder
    private func summaryCards(a: BuildRecord, b: BuildRecord) -> some View {
        let delta = b.totalDuration - a.totalDuration
        let deltaPercent = (delta / a.totalDuration) * 100

        HStack(spacing: 12) {
            StatCard(
                title: "Toplam Değişim",
                value: (delta >= 0 ? "+" : "") + analyzer.formattedDurationShort(delta),
                icon: delta >= 0 ? "arrow.up.right" : "arrow.down.right",
                color: delta > 0 ? .profilerRed : .profilerGreen
            )

            StatCard(
                title: "Yüzde Değişim",
                value: String(format: "%+.1f%%", deltaPercent),
                icon: "percent",
                color: deltaPercent > 0 ? .profilerRed : .profilerGreen
            )
        }
    }

    // MARK: - File Diff

    @ViewBuilder
    private func fileDiffSection(a: BuildRecord, b: BuildRecord) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            settingsSectionHeader(title: "Dosya Değişimleri", icon: "doc.text.magnifyingglass")

            let filesB = b.fileProfiles
            let filesA = a.fileProfiles

            if !filesB.isEmpty {
                ForEach(filesB, id: \.id) { fileB in
                    let matchingA = filesA.first { $0.fileName == fileB.fileName }
                    let prevTime = matchingA?.compileTime ?? 0
                    let delta = fileB.compileTime - prevTime

                    HStack(spacing: 10) {
                        // Status indicator
                        Circle()
                            .fill(delta > 1 ? Color.profilerRed : (delta < -1 ? Color.profilerGreen : Color.textTertiary))
                            .frame(width: 8, height: 8)

                        // File name
                        Text(fileB.fileName)
                            .font(.system(size: 13, weight: .medium, design: .monospaced))
                            .foregroundStyle(Color.textPrimary)
                            .lineLimit(1)

                        Spacer()

                        // Previous time
                        Text(String(format: "%.1fs", prevTime))
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundStyle(Color.textTertiary)

                        Image(systemName: "arrow.right")
                            .font(.system(size: 9))
                            .foregroundStyle(Color.textTertiary)

                        // New time
                        Text(String(format: "%.1fs", fileB.compileTime))
                            .font(.system(size: 12, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Color.textPrimary)

                        // Delta
                        Text(String(format: "%+.1fs", delta))
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundStyle(delta > 0 ? Color.profilerRed : Color.profilerGreen)
                            .frame(width: 50, alignment: .trailing)
                    }
                    .padding(.vertical, 8)
                    .padding(.horizontal, 12)

                    if fileB.id != filesB.last?.id {
                        Divider().overlay(Color.surfaceBorder)
                    }
                }
            } else {
                Text("Bu build'de detaylı dosya profili bulunmuyor.")
                    .font(.system(size: 13))
                    .foregroundStyle(Color.textTertiary)
                    .padding()
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "arrow.left.arrow.right.circle")
                .font(.system(size: 48))
                .foregroundStyle(Color.textTertiary)
            Text("Karşılaştırma Yapın")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.textPrimary)
            Text("Yukarıdaki seçicilerden iki farklı build seçin.\nFarkları görebilirsiniz.")
                .font(.system(size: 14))
                .foregroundStyle(Color.textTertiary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .glassCard()
    }

    @ViewBuilder
    private func settingsSectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.profilerCyan)
            Text(title)
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.textPrimary)
        }
    }
}
