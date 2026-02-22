//
//  SwiftBuildProfilerApp.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI
import SwiftData

@main
struct SwiftBuildProfilerApp: App {
    @StateObject private var analyzer = BuildAnalyzer()
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            BuildRecord.self,
            FileProfile.self,
            FunctionProfile.self,
            ModuleProfile.self,
            OptimizationSuggestion.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(analyzer)
                .onAppear {
                    let context = sharedModelContainer.mainContext
                    // Only load demo data if user has seen onboarding
                    // (onboarding handles initial data loading)
                    if hasSeenOnboarding {
                        DemoDataProvider.populateDemoData(in: context)
                    }
                    analyzer.configure(with: context)
                }
                .preferredColorScheme(.dark)
        }
        .modelContainer(sharedModelContainer)
    }
}
