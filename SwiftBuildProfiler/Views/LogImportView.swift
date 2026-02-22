//
//  LogImportView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData
import UniformTypeIdentifiers

struct LogImportView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss

    @State private var showFilePicker = false
    @State private var importState: ImportState = .idle
    @State private var importResult: ImportResult?

    enum ImportState {
        case idle
        case importing
        case done
        case error(String)
    }

    struct ImportResult {
        let fileCount: Int
        let functionCount: Int
        let moduleCount: Int
        let totalDuration: Double
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(Color.profilerCyan.opacity(0.1))
                        .frame(width: 120, height: 120)

                    Image(systemName: importIcon)
                        .font(.system(size: 48))
                        .foregroundStyle(Color.profilerCyan)
                }

                // Title
                VStack(spacing: 8) {
                    Text(importTitle)
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.textPrimary)

                    Text(importSubtitle)
                        .font(.system(size: 14))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 32)
                }

                // Result card (shown after import)
                if let result = importResult {
                    resultCard(result)
                }

                Spacer()

                // Action
                VStack(spacing: 12) {
                    switch importState {
                    case .idle, .error:
                        Button {
                            showFilePicker = true
                        } label: {
                            HStack(spacing: 8) {
                                Image(systemName: "doc.badge.plus")
                                Text(".xcactivitylog Dosyası Seç")
                            }
                            .font(.system(size: 16, weight: .bold))
                            .foregroundStyle(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(LinearGradient.cyanBlue)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        // How-to info
                        howToSection

                    case .importing:
                        ProgressView()
                            .tint(.profilerCyan)
                            .scaleEffect(1.3)
                        Text("Log analiz ediliyor...")
                            .font(.system(size: 14))
                            .foregroundStyle(Color.textTertiary)

                    case .done:
                        Button {
                            dismiss()
                        } label: {
                            Text("Dashboard'a Dön")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(LinearGradient.greenCyan)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 32)
            }
            .background(Color.surfacePrimary)
            .navigationTitle("Log Import")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Kapat") { dismiss() }
                        .foregroundStyle(Color.profilerCyan)
                }
            }
            .fileImporter(
                isPresented: $showFilePicker,
                allowedContentTypes: [UTType(filenameExtension: "xcactivitylog") ?? .data],
                allowsMultipleSelection: false
            ) { result in
                handleFileImport(result)
            }
        }
    }

    // MARK: - Dynamic Content

    private var importIcon: String {
        switch importState {
        case .idle: return "arrow.down.doc.fill"
        case .importing: return "gearshape.2.fill"
        case .done: return "checkmark.circle.fill"
        case .error: return "exclamationmark.triangle.fill"
        }
    }

    private var importTitle: String {
        switch importState {
        case .idle: return "Build Log İçe Aktar"
        case .importing: return "Analiz Ediliyor..."
        case .done: return "Import Başarılı!"
        case .error(let msg): return "Hata: \(msg)"
        }
    }

    private var importSubtitle: String {
        switch importState {
        case .idle: return "Xcode'un ürettiği .xcactivitylog dosyasını seçerek gerçek build verilerinizi analiz edin."
        case .importing: return "Build log parse ediliyor, dosyalar ve fonksiyonlar analiz ediliyor..."
        case .done: return "Build verileri başarıyla içe aktarıldı. Dashboard'da görüntüleyebilirsiniz."
        case .error: return "Dosya okunamadı. Lütfen geçerli bir .xcactivitylog dosyası seçin."
        }
    }

    // MARK: - Result Card

    @ViewBuilder
    private func resultCard(_ result: ImportResult) -> some View {
        HStack(spacing: 16) {
            resultStat(value: "\(result.fileCount)", label: "Dosya", color: .profilerCyan)
            resultStat(value: "\(result.functionCount)", label: "Fonksiyon", color: .profilerOrange)
            resultStat(value: "\(result.moduleCount)", label: "Modül", color: .profilerPurple)
            resultStat(value: analyzer.formattedDuration(result.totalDuration), label: "Toplam", color: .profilerGreen)
        }
        .padding(16)
        .glassCard()
        .padding(.horizontal, 16)
    }

    @ViewBuilder
    private func resultStat(value: String, label: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.system(size: 18, weight: .bold, design: .monospaced))
                .foregroundStyle(color)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(Color.textTertiary)
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - How To

    private var howToSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("📍 Log dosyasını nerede bulursunuz?")
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Color.textSecondary)

            VStack(alignment: .leading, spacing: 4) {
                stepRow(num: "1", text: "Xcode'da projenizi build edin")
                stepRow(num: "2", text: "Report Navigator'a gidin (⌘9)")
                stepRow(num: "3", text: "Build log'a sağ tıklayın → Show in Finder")
                stepRow(num: "4", text: ".xcactivitylog dosyasını iPhone'unuza AirDrop ile gönderin")
            }
        }
        .padding(16)
        .glassCard()
        .padding(.horizontal, 24)
    }

    @ViewBuilder
    private func stepRow(num: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Text(num)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundStyle(Color.profilerCyan)
                .frame(width: 18, height: 18)
                .background(Color.profilerCyan.opacity(0.15))
                .clipShape(Circle())
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(Color.textTertiary)
        }
    }

    // MARK: - File Import Handler

    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            importState = .importing

            guard url.startAccessingSecurityScopedResource() else {
                importState = .error("Dosya erişim izni alınamadı")
                return
            }
            defer { url.stopAccessingSecurityScopedResource() }

            if let parseResult = XcodebuildLogParser.parseActivityLog(at: url) {
                let record = BuildRecord(
                    date: .now,
                    totalDuration: parseResult.totalDuration,
                    scheme: parseResult.scheme,
                    fileCount: parseResult.fileProfiles.count,
                    moduleCount: parseResult.moduleProfiles.count,
                    potentialSavings: 0
                )

                for fp in parseResult.fileProfiles {
                    fp.buildRecord = record
                    modelContext.insert(fp)
                }
                for fnp in parseResult.functionProfiles {
                    fnp.buildRecord = record
                    modelContext.insert(fnp)
                }
                for mp in parseResult.moduleProfiles {
                    mp.buildRecord = record
                    modelContext.insert(mp)
                }

                modelContext.insert(record)
                try? modelContext.save()

                analyzer.configure(with: modelContext)

                importResult = ImportResult(
                    fileCount: parseResult.fileProfiles.count,
                    functionCount: parseResult.functionProfiles.count,
                    moduleCount: parseResult.moduleProfiles.count,
                    totalDuration: parseResult.totalDuration
                )
                importState = .done
            } else {
                importState = .error("Log parse edilemedi")
            }

        case .failure(let error):
            importState = .error(error.localizedDescription)
        }
    }
}
