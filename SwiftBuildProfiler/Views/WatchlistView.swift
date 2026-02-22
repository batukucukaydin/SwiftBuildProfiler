//
//  WatchlistView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData
import Charts

struct WatchlistView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @Query(filter: #Predicate<FileProfile> { $0.isPinned == true },
           sort: \FileProfile.compileTime, order: .reverse)
    var pinnedFiles: [FileProfile]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                SectionHeader(
                    title: "Watchlist",
                    icon: "pin.fill",
                    subtitle: "\(pinnedFiles.count) dosya takip ediliyor"
                )

                if pinnedFiles.isEmpty {
                    emptyState
                } else {
                    ForEach(pinnedFiles, id: \.id) { file in
                        watchlistCard(file)
                    }
                }
            }
            .padding(16)
        }
        .background(Color.surfacePrimary)
    }

    // MARK: - Watchlist Card

    @ViewBuilder
    private func watchlistCard(_ file: FileProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Header
            HStack {
                Image(systemName: "pin.fill")
                    .font(.system(size: 12))
                    .foregroundStyle(Color.profilerOrange)

                Text(file.fileName)
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.profilerCyan)

                Spacer()

                Text(String(format: "%.1fs", file.compileTime))
                    .font(.system(size: 18, weight: .bold, design: .monospaced))
                    .foregroundStyle(Color.textPrimary)
            }

            // Stats row
            HStack(spacing: 16) {
                miniStat(label: "Satır", value: "\(file.lineCount)", icon: "text.alignleft")
                miniStat(label: "Karmaşıklık", value: "\(file.complexityScore)/10", icon: "brain")
                miniStat(label: "Build %", value: String(format: "%.1f%%", file.percentageOfBuild), icon: "chart.pie")
            }

            // Change indicator
            HStack {
                if file.compileTimeChange > 0 {
                    Image(systemName: "arrow.up.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.profilerRed)
                    Text("Son değişiklikte +\(String(format: "%.1fs", file.compileTimeChange)) yavaşladı")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.profilerRed)
                } else if file.compileTimeChange < 0 {
                    Image(systemName: "arrow.down.right")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.profilerGreen)
                    Text("Son değişiklikte \(String(format: "%.1fs", abs(file.compileTimeChange))) hızlandı")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.profilerGreen)
                } else {
                    Image(systemName: "equal")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(Color.textTertiary)
                    Text("Değişiklik yok")
                        .font(.system(size: 12))
                        .foregroundStyle(Color.textTertiary)
                }
                Spacer()
            }
            .padding(10)
            .background(Color.white.opacity(0.03))
            .clipShape(RoundedRectangle(cornerRadius: 8))

            // Blame info
            HStack(spacing: 8) {
                Image(systemName: "person.fill")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.profilerPurple)
                Text(file.lastAuthor)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.textSecondary)
                Text("·")
                    .foregroundStyle(Color.textTertiary)
                Text(file.lastCommitMessage)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textTertiary)
                    .lineLimit(1)
            }

            // Unpin button
            HStack {
                Spacer()
                Button {
                    withAnimation(.spring(response: 0.3)) {
                        file.isPinned = false
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "pin.slash")
                            .font(.system(size: 11))
                        Text("Takipten Çıkar")
                            .font(.system(size: 11, weight: .medium))
                    }
                    .foregroundStyle(Color.textTertiary)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.white.opacity(0.05))
                    .clipShape(Capsule())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(16)
        .glassCard()
    }

    // MARK: - Mini Stat

    @ViewBuilder
    private func miniStat(label: String, value: String, icon: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 10))
                .foregroundStyle(Color.textTertiary)
            Text(value)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundStyle(Color.textSecondary)
        }
    }

    // MARK: - Empty State

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "pin.circle")
                .font(.system(size: 48))
                .foregroundStyle(Color.textTertiary)
            Text("Watchlist Boş")
                .font(.system(size: 18, weight: .bold))
                .foregroundStyle(Color.textPrimary)
            Text("Slowest Files ekranında dosyaları\npin'leyerek watchlist'e ekleyin.")
                .font(.system(size: 14))
                .foregroundStyle(Color.textTertiary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
        .frame(maxWidth: .infinity)
        .glassCard()
    }
}
