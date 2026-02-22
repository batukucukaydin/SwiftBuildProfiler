//
//  SettingsView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @Environment(\.modelContext) private var modelContext

    @AppStorage("warningThreshold") private var warningThreshold: Double = 5.0
    @AppStorage("criticalThreshold") private var criticalThreshold: Double = 15.0
    @AppStorage("moduleSlowThreshold") private var moduleSlowThreshold: Double = 30.0
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = true

    @State private var showDeleteConfirmation = false
    @State private var showReloadConfirmation = false
    @State private var showDeletedAlert = false

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Thresholds Section
                thresholdSection

                // Data Management Section
                dataSection

                // About Section
                aboutSection
            }
            .padding(16)
        }
        .background(Color.surfacePrimary)
        .alert("Tüm Veriler Silinsin Mi?", isPresented: $showDeleteConfirmation) {
            Button("Sil", role: .destructive) { deleteAllData() }
            Button("İptal", role: .cancel) {}
        } message: {
            Text("Tüm build geçmişi ve analiz verileri kalıcı olarak silinecek.")
        }
        .alert("Demo Veri Yenilensin Mi?", isPresented: $showReloadConfirmation) {
            Button("Yenile", role: .destructive) { reloadDemoData() }
            Button("İptal", role: .cancel) {}
        } message: {
            Text("Mevcut veriler silinip yeni demo veri yüklenecek.")
        }
        .alert("Başarılı", isPresented: $showDeletedAlert) {
            Button("Tamam") {}
        } message: {
            Text("İşlem başarıyla tamamlandı.")
        }
    }

    // MARK: - Thresholds

    private var thresholdSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            settingsSectionHeader(title: "Eşik Değerleri", icon: "slider.horizontal.3")

            // Warning threshold
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Warning Eşiği")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.textPrimary)
                    Spacer()
                    Text(String(format: "%.1fs", warningThreshold))
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.profilerOrange)
                }
                Slider(value: $warningThreshold, in: 1...30, step: 0.5)
                    .tint(.profilerOrange)
                Text("Bu değerin üzerindeki dosyalar ⚠️ Warning olarak işaretlenir")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.textTertiary)
            }

            Divider().overlay(Color.surfaceBorder)

            // Critical threshold
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Critical Eşiği")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.textPrimary)
                    Spacer()
                    Text(String(format: "%.1fs", criticalThreshold))
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.profilerRed)
                }
                Slider(value: $criticalThreshold, in: 5...60, step: 1)
                    .tint(.profilerRed)
                Text("Bu değerin üzerindeki dosyalar 🔴 Critical olarak işaretlenir")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.textTertiary)
            }

            Divider().overlay(Color.surfaceBorder)

            // Module slow threshold
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Yavaş Modül Eşiği")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(Color.textPrimary)
                    Spacer()
                    Text(String(format: "%.0fs", moduleSlowThreshold))
                        .font(.system(size: 14, weight: .bold, design: .monospaced))
                        .foregroundStyle(Color.profilerPurple)
                }
                Slider(value: $moduleSlowThreshold, in: 10...120, step: 5)
                    .tint(.profilerPurple)
                Text("Toplam derleme süresi bu değeri aşan modüller 'Needs Optimization' olarak işaretlenir")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.textTertiary)
            }
        }
        .padding(20)
        .glassCard()
    }

    // MARK: - Data Management

    private var dataSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            settingsSectionHeader(title: "Veri Yönetimi", icon: "externaldrive.fill")

            Button {
                showReloadConfirmation = true
            } label: {
                settingsRow(
                    icon: "arrow.clockwise.circle.fill",
                    iconColor: .profilerCyan,
                    title: "Demo Veriyi Yeniden Yükle",
                    subtitle: "Mevcut veriyi silip taze demo veri oluşturur"
                )
            }
            .buttonStyle(.plain)

            Divider().overlay(Color.surfaceBorder)

            Button {
                showDeleteConfirmation = true
            } label: {
                settingsRow(
                    icon: "trash.circle.fill",
                    iconColor: .profilerRed,
                    title: "Tüm Verileri Sil",
                    subtitle: "Build geçmişi ve analiz verilerini kalıcı olarak siler"
                )
            }
            .buttonStyle(.plain)

            Divider().overlay(Color.surfaceBorder)

            Button {
                hasSeenOnboarding = false
            } label: {
                settingsRow(
                    icon: "hand.wave.fill",
                    iconColor: .profilerGreen,
                    title: "Onboarding'i Tekrar Göster",
                    subtitle: "Uygulama tanıtım ekranını bir sonraki açılışta gösterir"
                )
            }
            .buttonStyle(.plain)
        }
        .padding(20)
        .glassCard()
    }

    // MARK: - About

    private var aboutSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            settingsSectionHeader(title: "Hakkında", icon: "info.circle.fill")

            infoRow(label: "Uygulama", value: "SwiftBuildProfiler")
            Divider().overlay(Color.surfaceBorder)
            infoRow(label: "Versiyon", value: "1.0.0")
            Divider().overlay(Color.surfaceBorder)
            infoRow(label: "Platform", value: "iOS 17+")
            Divider().overlay(Color.surfaceBorder)
            infoRow(label: "Geliştirici", value: "Batuhan Kucukaydın")
            Divider().overlay(Color.surfaceBorder)
            infoRow(label: "Framework", value: "SwiftUI + SwiftData + Charts")
        }
        .padding(20)
        .glassCard()
    }

    // MARK: - Helpers

    @ViewBuilder
    private func settingsSectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(Color.profilerCyan)
            Text(title)
                .font(.system(size: 17, weight: .bold))
                .foregroundStyle(Color.textPrimary)
        }
        .padding(.bottom, 4)
    }

    @ViewBuilder
    private func settingsRow(icon: String, iconColor: Color, title: String, subtitle: String) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(iconColor)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(Color.textPrimary)
                Text(subtitle)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.textTertiary)
            }

            Spacer()

            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.textTertiary)
        }
        .padding(.vertical, 4)
    }

    @ViewBuilder
    private func infoRow(label: String, value: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(Color.textSecondary)
            Spacer()
            Text(value)
                .font(.system(size: 14, weight: .medium, design: .monospaced))
                .foregroundStyle(Color.textPrimary)
        }
    }

    // MARK: - Actions

    private func deleteAllData() {
        try? modelContext.delete(model: BuildRecord.self)
        try? modelContext.delete(model: FileProfile.self)
        try? modelContext.delete(model: FunctionProfile.self)
        try? modelContext.delete(model: ModuleProfile.self)
        try? modelContext.delete(model: OptimizationSuggestion.self)
        try? modelContext.save()
        analyzer.loadLatestBuild()
        analyzer.calculateTrend()
        showDeletedAlert = true
    }

    private func reloadDemoData() {
        deleteAllData()
        DemoDataProvider.populateDemoData(in: modelContext)
        analyzer.configure(with: modelContext)
        showDeletedAlert = true
    }
}
