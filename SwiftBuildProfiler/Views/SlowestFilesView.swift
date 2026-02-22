//
//  SlowestFilesView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData

struct SlowestFilesView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @Query(sort: \FileProfile.compileTime, order: .reverse) var files: [FileProfile]

    @State private var selectedFile: FileProfile?
    @State private var searchText = ""
    @State private var selectedModule: String? = nil
    @State private var sortOption: SortOption = .compileTime

    enum SortOption: String, CaseIterable {
        case compileTime = "Süre"
        case lineCount = "Satır"
        case change = "Değişim"
    }

    private var filteredFiles: [FileProfile] {
        var result = files

        // Search filter
        if !searchText.isEmpty {
            result = result.filter { $0.fileName.localizedCaseInsensitiveContains(searchText) }
        }

        // Module filter
        if let module = selectedModule {
            result = result.filter { $0.filePath.contains(module) }
        }

        // Sort
        switch sortOption {
        case .compileTime:
            result.sort { $0.compileTime > $1.compileTime }
        case .lineCount:
            result.sort { $0.lineCount > $1.lineCount }
        case .change:
            result.sort { $0.compileTimeChange > $1.compileTimeChange }
        }

        return result
    }

    private var availableModules: [String] {
        let modules = Set(files.compactMap { file -> String? in
            let parts = file.filePath.components(separatedBy: "/")
            return parts.count >= 3 ? parts[2] : nil
        })
        return Array(modules).sorted()
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                SectionHeader(
                    title: "En Yavaş Dosyalar",
                    icon: "tortoise.fill",
                    subtitle: "\(filteredFiles.count)/\(files.count) dosya"
                )

                // Search bar
                searchBar

                // Filter chips
                filterChips

                // File list
                ForEach(Array(filteredFiles.enumerated()), id: \.element.id) { index, file in
                    fileRow(file, rank: index + 1)
                        .onTapGesture {
                            withAnimation(.spring(response: 0.3)) {
                                selectedFile = selectedFile?.id == file.id ? nil : file
                            }
                        }
                }
            }
            .padding(16)
        }
        .background(Color.surfacePrimary)
    }

    // MARK: - Search Bar

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 14))
                .foregroundStyle(Color.textTertiary)

            TextField("Dosya ara...", text: $searchText)
                .font(.system(size: 14))
                .foregroundStyle(Color.textPrimary)
                .autocorrectionDisabled()
                .textInputAutocapitalization(.never)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 14))
                        .foregroundStyle(Color.textTertiary)
                }
            }
        }
        .padding(12)
        .background(Color.white.opacity(0.04))
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.surfaceBorder, lineWidth: 1)
        )
    }

    // MARK: - Filter Chips

    private var filterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Sort options
                ForEach(SortOption.allCases, id: \.self) { option in
                    Button {
                        withAnimation(.spring(response: 0.25)) {
                            sortOption = option
                        }
                    } label: {
                        Text(option.rawValue)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(sortOption == option ? .white : Color.textTertiary)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(sortOption == option ? Color.profilerCyan.opacity(0.3) : Color.white.opacity(0.04))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }

                Divider()
                    .frame(height: 20)
                    .overlay(Color.surfaceBorder)

                // Module filters
                ForEach(availableModules, id: \.self) { module in
                    Button {
                        withAnimation(.spring(response: 0.25)) {
                            selectedModule = selectedModule == module ? nil : module
                        }
                    } label: {
                        Text(module)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(selectedModule == module ? .white : Color.textTertiary)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(selectedModule == module ? Color.profilerPurple.opacity(0.3) : Color.white.opacity(0.04))
                            .clipShape(Capsule())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    // MARK: - File Row

    @ViewBuilder
    private func fileRow(_ file: FileProfile, rank: Int) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 14) {
                // Rank
                ZStack {
                    Circle()
                        .fill(rankColor(rank).opacity(0.15))
                        .frame(width: 36, height: 36)
                    Text("\(rank)")
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(rankColor(rank))
                }

                // File info
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Text(file.fileName)
                            .font(.system(size: 14, weight: .semibold, design: .monospaced))
                            .foregroundStyle(Color.profilerCyan)

                        if file.isPinned {
                            Image(systemName: "pin.fill")
                                .font(.system(size: 9))
                                .foregroundStyle(Color.profilerOrange)
                        }
                    }

                    HStack(spacing: 8) {
                        Label("\(file.lineCount) satır", systemImage: "text.alignleft")
                        Label("Karmaşıklık: \(file.complexityScore)/10", systemImage: "brain")
                    }
                    .font(.system(size: 11))
                    .foregroundStyle(Color.textTertiary)

                    AnimatedProgressBar(
                        progress: file.percentageOfBuild / 15.0,
                        color: rankColor(rank)
                    )
                    .padding(.top, 2)
                }

                Spacer()

                // Compile time
                VStack(alignment: .trailing, spacing: 2) {
                    Text(String(format: "%.1fs", file.compileTime))
                        .font(.system(size: 18, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.textPrimary)
                    Text(String(format: "%.1f%% build", file.percentageOfBuild))
                        .font(.system(size: 11))
                        .foregroundStyle(Color.textTertiary)

                    if file.compileTimeChange > 0 {
                        Text("+\(String(format: "%.1fs", file.compileTimeChange))")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Color.profilerRed)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.profilerRed.opacity(0.12))
                            .clipShape(Capsule())
                    } else if file.compileTimeChange < 0 {
                        Text("\(String(format: "%.1fs", file.compileTimeChange))")
                            .font(.system(size: 10, weight: .semibold))
                            .foregroundStyle(Color.profilerGreen)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.profilerGreen.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }

                Image(systemName: selectedFile?.id == file.id ? "chevron.up" : "chevron.down")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.textTertiary)
            }
            .padding(14)

            // Expanded detail
            if selectedFile?.id == file.id {
                Divider().overlay(Color.surfaceBorder)

                VStack(alignment: .leading, spacing: 10) {
                    HStack {
                        Image(systemName: "person.fill")
                            .foregroundStyle(Color.profilerPurple)
                        Text("Son değişiklik:")
                            .foregroundStyle(Color.textSecondary)
                        Text(file.lastAuthor)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.profilerPurple)
                    }
                    .font(.system(size: 12))

                    HStack {
                        Image(systemName: "text.bubble.fill")
                            .foregroundStyle(Color.profilerBlue)
                        Text(file.lastCommitMessage)
                            .font(.system(size: 12))
                            .foregroundStyle(Color.textSecondary)
                    }

                    if let date = file.lastCommitDate {
                        HStack {
                            Image(systemName: "calendar")
                                .foregroundStyle(Color.profilerOrange)
                            Text(date, style: .relative)
                                .font(.system(size: 12))
                                .foregroundStyle(Color.textTertiary)
                            Text("önce")
                                .font(.system(size: 12))
                                .foregroundStyle(Color.textTertiary)
                        }
                    }

                    if file.compileTimeChange > 2 {
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(Color.profilerRed)
                            Text("Bu değişiklik derleme süresini \(String(format: "%.1fs", file.compileTimeChange)) uzattı")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.profilerRed)
                        }
                        .padding(8)
                        .background(Color.profilerRed.opacity(0.08))
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    // Pin/Unpin button
                    HStack {
                        Spacer()
                        Button {
                            withAnimation(.spring(response: 0.3)) {
                                file.isPinned.toggle()
                            }
                        } label: {
                            HStack(spacing: 4) {
                                Image(systemName: file.isPinned ? "pin.slash.fill" : "pin.fill")
                                    .font(.system(size: 11))
                                Text(file.isPinned ? "Watchlist'ten Çıkar" : "Watchlist'e Ekle")
                                    .font(.system(size: 11, weight: .medium))
                            }
                            .foregroundStyle(file.isPinned ? Color.profilerRed : Color.profilerOrange)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background((file.isPinned ? Color.profilerRed : Color.profilerOrange).opacity(0.1))
                            .clipShape(Capsule())
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(14)
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
        .glassCard(cornerRadius: 12)
    }

    private func rankColor(_ rank: Int) -> Color {
        switch rank {
        case 1: return .profilerRed
        case 2: return .profilerOrange
        case 3: return .profilerYellow
        default: return .profilerCyan
        }
    }
}
