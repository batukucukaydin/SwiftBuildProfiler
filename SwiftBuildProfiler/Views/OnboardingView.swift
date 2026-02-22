//
//  OnboardingView.swift
//  SwiftBuildProfiler
//
//  Created by Batuhan Kucukaydın on 22.02.2026.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding: Bool = false
    @Environment(\.modelContext) private var modelContext

    @State private var currentPage = 0
    @State private var animateIcons = false

    let onComplete: () -> Void

    private let pages: [(icon: String, title: String, subtitle: String, color: Color)] = [
        ("chart.bar.doc.horizontal.fill", "Build Loglarını Analiz Et",
         "Xcode'un ürettiği .xcactivitylog dosyalarını içe aktararak derleme performansını ölç. Her dosyanın ve fonksiyonun ne kadar sürdüğünü gör.",
         .profilerCyan),
        ("tortoise.fill", "Darboğazları Keşfet",
         "En yavaş dosyaları, fonksiyonları ve modülleri keşfet. Hangi kod parçasının build süresini en çok uzattığını anla.",
         .profilerOrange),
        ("bolt.fill", "Optimizasyonları Uygula",
         "Akıllı optimizasyon önerileri ile build süreni %20'ye kadar kısalt. Trend grafiğiyle ilerlemeyi takip et.",
         .profilerGreen),
    ]

    var body: some View {
        ZStack {
            Color.surfacePrimary.ignoresSafeArea()

            VStack(spacing: 32) {
                Spacer()

                // Icon
                ZStack {
                    Circle()
                        .fill(pages[currentPage].color.opacity(0.1))
                        .frame(width: 140, height: 140)
                        .scaleEffect(animateIcons ? 1.0 : 0.6)

                    Circle()
                        .fill(pages[currentPage].color.opacity(0.05))
                        .frame(width: 190, height: 190)
                        .scaleEffect(animateIcons ? 1.0 : 0.4)

                    Image(systemName: pages[currentPage].icon)
                        .font(.system(size: 56))
                        .foregroundStyle(pages[currentPage].color)
                        .scaleEffect(animateIcons ? 1.0 : 0.5)
                }
                .animation(.spring(response: 0.6, dampingFraction: 0.7), value: animateIcons)
                .animation(.spring(response: 0.5), value: currentPage)

                // Title
                VStack(spacing: 12) {
                    Text(pages[currentPage].title)
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundStyle(Color.textPrimary)
                        .multilineTextAlignment(.center)

                    Text(pages[currentPage].subtitle)
                        .font(.system(size: 15))
                        .foregroundStyle(Color.textSecondary)
                        .multilineTextAlignment(.center)
                        .lineSpacing(4)
                        .padding(.horizontal, 32)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Spacer()

                // Page Indicator
                HStack(spacing: 8) {
                    ForEach(0..<pages.count, id: \.self) { index in
                        Capsule()
                            .fill(index == currentPage ? pages[currentPage].color : Color.white.opacity(0.15))
                            .frame(width: index == currentPage ? 24 : 8, height: 8)
                            .animation(.spring(response: 0.3), value: currentPage)
                    }
                }

                // Buttons
                VStack(spacing: 12) {
                    if currentPage < pages.count - 1 {
                        Button {
                            withAnimation(.spring(response: 0.4)) {
                                currentPage += 1
                            }
                        } label: {
                            Text("Devam")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [pages[currentPage].color, pages[currentPage].color.opacity(0.7)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    } else {
                        // Last page: two actions
                        Button {
                            hasSeenOnboarding = true
                            DemoDataProvider.populateDemoData(in: modelContext)
                            onComplete()
                        } label: {
                            Text("🚀 Demo Veri ile Başla")
                                .font(.system(size: 16, weight: .bold))
                                .foregroundStyle(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 16)
                                .background(
                                    LinearGradient(
                                        colors: [.profilerCyan, .profilerBlue],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }

                        Button {
                            hasSeenOnboarding = true
                            onComplete()
                        } label: {
                            Text("Daha Sonra Başla")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(Color.textTertiary)
                        }
                    }

                    if currentPage < pages.count - 1 {
                        Button {
                            hasSeenOnboarding = true
                            DemoDataProvider.populateDemoData(in: modelContext)
                            onComplete()
                        } label: {
                            Text("Atla")
                                .font(.system(size: 14, weight: .medium))
                                .foregroundStyle(Color.textTertiary)
                        }
                    }
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 0.6).delay(0.2)) {
                animateIcons = true
            }
        }
    }
}
