//
//  ContentView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData

struct ContentView: View {
    @EnvironmentObject var analyzer: BuildAnalyzer
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false

    @State private var selectedTab = 0
    @State private var showLogImport = false
    @State private var showShareSheet = false
    @State private var reportURL: URL?

    var body: some View {
        ZStack {
            if !hasSeenOnboarding {
                OnboardingView {
                    withAnimation(.spring(response: 0.5)) {
                        hasSeenOnboarding = true
                    }
                }
            } else {
                mainTabView
            }
        }
        .sheet(isPresented: $showLogImport) {
            LogImportView()
        }
        .sheet(isPresented: $showShareSheet) {
            if let url = reportURL {
                ShareSheet(activityItems: [url])
            }
        }
    }

    // MARK: - Main Tab View

    private var mainTabView: some View {
        TabView(selection: $selectedTab) {
            // Dashboard
            NavigationStack {
                DashboardView()
                    .navigationTitle("Dashboard")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarLeading) {
                            Button { showLogImport = true } label: {
                                Image(systemName: "arrow.down.doc.fill")
                                    .foregroundStyle(Color.profilerCyan)
                            }
                        }
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button { exportHTMLReport() } label: {
                                Image(systemName: "square.and.arrow.up")
                                    .foregroundStyle(Color.profilerCyan)
                            }
                        }
                    }
            }
            .tag(0)
            .tabItem { Label("Dashboard", systemImage: "gauge.with.dots.needle.33percent") }

            // Files
            NavigationStack {
                SlowestFilesView()
                    .navigationTitle("Dosyalar")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tag(1)
            .tabItem { Label("Dosyalar", systemImage: "tortoise.fill") }

            // Functions
            NavigationStack {
                SlowestFunctionsView()
                    .navigationTitle("Fonksiyonlar")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tag(2)
            .tabItem { Label("Fonksiyonlar", systemImage: "flame.fill") }

            // Comparison
            NavigationStack {
                BuildComparisonView()
                    .navigationTitle("Karşılaştırma")
                    .navigationBarTitleDisplayMode(.inline)
            }
            .tag(3)
            .tabItem { Label("Diff", systemImage: "arrow.left.arrow.right") }

            // More (sub-tabs accessible via navigation)
            NavigationStack {
                MoreView(
                    selectedTab: $selectedTab,
                    showLogImport: $showLogImport
                )
                .navigationTitle("Daha Fazla")
                .navigationBarTitleDisplayMode(.inline)
            }
            .tag(4)
            .tabItem { Label("Daha Fazla", systemImage: "ellipsis.circle.fill") }
        }
        .tint(.profilerCyan)
    }

    // MARK: - Export

    private func exportHTMLReport() {
        let html = analyzer.generateHTMLReport()
        let tempDir = FileManager.default.temporaryDirectory
        let fileURL = tempDir.appendingPathComponent("build-profile.html")
        do {
            try html.write(to: fileURL, atomically: true, encoding: .utf8)
            reportURL = fileURL
            showShareSheet = true
        } catch {
            print("Failed to write report: \(error)")
        }
    }
}

// MARK: - More View (overflow tabs)

struct MoreView: View {
    @Binding var selectedTab: Int
    @Binding var showLogImport: Bool

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                moreRow(icon: "square.stack.3d.up.fill", title: "Modül Analizi",
                        subtitle: "Modül bazlı derleme performansı", color: .profilerPurple,
                        destination: AnyView(ModuleAnalysisView()))

                moreRow(icon: "chart.xyaxis.line", title: "Trend Grafiği",
                        subtitle: "30 günlük build süresi trendi", color: .profilerBlue,
                        destination: AnyView(TrendChartView()))

                moreRow(icon: "bolt.fill", title: "Optimizasyonlar",
                        subtitle: "Performans iyileştirme önerileri", color: .profilerGreen,
                        destination: AnyView(OptimizationView()))

                moreRow(icon: "pin.fill", title: "Watchlist",
                        subtitle: "Takip edilen dosyalar", color: .profilerOrange,
                        destination: AnyView(WatchlistView()))

                moreRow(icon: "arrow.down.doc.fill", title: "Log İçe Aktar",
                        subtitle: ".xcactivitylog dosyası yükle", color: .profilerCyan,
                        destination: nil, action: { showLogImport = true })

                moreRow(icon: "gearshape.fill", title: "Ayarlar",
                        subtitle: "Eşik değerleri ve veri yönetimi", color: .textSecondary,
                        destination: AnyView(SettingsView()))
            }
            .padding(16)
        }
        .background(Color.surfacePrimary)
    }

    @ViewBuilder
    private func moreRow(icon: String, title: String, subtitle: String, color: Color,
                         destination: AnyView?, action: (() -> Void)? = nil) -> some View {
        if let destination = destination {
            NavigationLink {
                destination
                    .navigationTitle(title)
                    .navigationBarTitleDisplayMode(.inline)
            } label: {
                moreRowContent(icon: icon, title: title, subtitle: subtitle, color: color)
            }
            .buttonStyle(.plain)
        } else {
            Button { action?() } label: {
                moreRowContent(icon: icon, title: title, subtitle: subtitle, color: color)
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private func moreRowContent(icon: String, title: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 20))
                .foregroundStyle(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 15, weight: .semibold))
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
        .padding(14)
        .glassCard(cornerRadius: 12)
    }
}

// MARK: - UIKit Share Sheet Wrapper

struct ShareSheet: UIViewControllerRepresentable {
    let activityItems: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: activityItems, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
