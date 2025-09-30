//
//  OnboardingView.swift
//  TaskMasterPin
//
//  Created by Вячеслав on 9/30/25.
//

import SwiftUI

struct OnboardingView: View {
    @AppStorage("hasCompletedOnboarding") private var hasCompletedOnboarding = false
    @State private var currentPage = 0
    @State private var showMainApp = false
    
    private let onboardingPages = [
        OnboardingPage(
            title: "Welcome to TaskMasterPin",
            description: "Your ultimate companion for task automation and reading productivity. Streamline your daily routines and transform your reading habits.",
            imageName: "checkmark.circle.fill",
            color: Color(hex: "#06dbab")
        ),
        OnboardingPage(
            title: "Automate Your Tasks",
            description: "Set up intelligent task automation with time-based triggers, location awareness, and smart reminders. Let TaskMasterPin handle the routine while you focus on what matters.",
            imageName: "gearshape.2.fill",
            color: Color(hex: "#ff2300")
        ),
        OnboardingPage(
            title: "Reading Companion",
            description: "Transform your reading experience by converting book insights into actionable tasks. Track your progress, set reading goals, and never lose a valuable insight again.",
            imageName: "book.fill",
            color: Color(hex: "#06dbab")
        ),
        OnboardingPage(
            title: "Smart Notifications",
            description: "Stay on track with intelligent push notifications that adapt to your schedule. Get reminded at the perfect time without being overwhelmed.",
            imageName: "bell.fill",
            color: Color(hex: "#ff2300")
        ),
        OnboardingPage(
            title: "Track Your Progress",
            description: "Visualize your productivity with detailed statistics and insights. See your completion rates, identify patterns, and celebrate your achievements.",
            imageName: "chart.bar.fill",
            color: Color(hex: "#06dbab")
        )
    ]
    
    var body: some View {
        ZStack {
            Color(hex: "#0d1017")
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Progress indicator
                HStack {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        Circle()
                            .fill(index <= currentPage ? Color(hex: "#06dbab") : Color.gray.opacity(0.3))
                            .frame(width: 8, height: 8)
                            .scaleEffect(index == currentPage ? 1.2 : 1.0)
                            .animation(.easeInOut(duration: 0.3), value: currentPage)
                    }
                }
                .padding(.top, 20)
                .padding(.horizontal)
                
                // Content
                TabView(selection: $currentPage) {
                    ForEach(0..<onboardingPages.count, id: \.self) { index in
                        OnboardingPageView(page: onboardingPages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(PageTabViewStyle(indexDisplayMode: .never))
                .animation(.easeInOut, value: currentPage)
                
                // Navigation buttons
                HStack {
                    if currentPage > 0 {
                        Button("Previous") {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage -= 1
                            }
                        }
                        .foregroundColor(Color(hex: "#06dbab"))
                        .font(.system(size: 16, weight: .medium))
                    }
                    
                    Spacer()
                    
                    if currentPage < onboardingPages.count - 1 {
                        Button("Next") {
                            withAnimation(.easeInOut(duration: 0.3)) {
                                currentPage += 1
                            }
                        }
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.horizontal, 24)
                        .padding(.vertical, 12)
                        .background(Color(hex: "#ff2300"))
                        .cornerRadius(25)
                    } else {
                        Button("Get Started") {
                            completeOnboarding()
                        }
                        .foregroundColor(.white)
                        .font(.system(size: 16, weight: .semibold))
                        .padding(.horizontal, 32)
                        .padding(.vertical, 12)
                        .background(Color(hex: "#06dbab"))
                        .cornerRadius(25)
                    }
                }
                .padding(.horizontal, 30)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            // Request notification permission during onboarding
            NotificationService.shared.requestPermission()
        }
    }
    
    private func completeOnboarding() {
        withAnimation(.easeInOut(duration: 0.5)) {
            hasCompletedOnboarding = true
            showMainApp = true
        }
    }
}

struct OnboardingPageView: View {
    let page: OnboardingPage
    
    var body: some View {
        VStack(spacing: 40) {
            Spacer()
            
            // Icon
            Image(systemName: page.imageName)
                .font(.system(size: 80, weight: .light))
                .foregroundColor(page.color)
                .padding(.bottom, 20)
            
            // Title
            Text(page.title)
                .font(.system(size: 28, weight: .bold))
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 30)
            
            // Description
            Text(page.description)
                .font(.system(size: 16, weight: .regular))
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
                .padding(.horizontal, 40)
            
            Spacer()
        }
    }
}

struct OnboardingPage {
    let title: String
    let description: String
    let imageName: String
    let color: Color
}

// Color extension for hex colors
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

#Preview {
    OnboardingView()
}
