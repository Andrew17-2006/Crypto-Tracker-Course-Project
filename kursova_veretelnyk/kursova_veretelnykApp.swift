//
//  CryptoTrackerApp.swift
//  CryptoTracker
//
//  Головний файл додатку
//

import SwiftUI

@main
struct CryptoTrackerApp: App {
    
    @AppStorage("isDarkMode") private var isDarkMode = false
    
    init() {
        setupAppearance()
    }
    
    var body: some Scene {
        WindowGroup {
            SplashScreenView()
                .preferredColorScheme(isDarkMode ? .dark : .light)
        }
    }
    
    private func setupAppearance() {
        let navigationBarAppearance = UINavigationBarAppearance()
        navigationBarAppearance.configureWithDefaultBackground()
        UINavigationBar.appearance().standardAppearance = navigationBarAppearance
        UINavigationBar.appearance().compactAppearance = navigationBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationBarAppearance
        
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithDefaultBackground()
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }
}

struct MainTabView: View {
    
    @State private var selectedTab = 0
    
    var body: some View {
        TabView(selection: $selectedTab) {
            CryptoListView()
                .tabItem {
                    Label("Криптовалюти", systemImage: "bitcoinsign.circle.fill")
                }
                .tag(0)
            
            WatchlistView()
                .tabItem {
                    Label("Моніторинг", systemImage: "star.fill")
                }
                .tag(1)
            
            SearchView()
                .tabItem {
                    Label("Пошук", systemImage: "magnifyingglass")
                }
                .tag(2)
            
            ProfileView(selectedTab: $selectedTab)
                .tabItem {
                    Label("Профіль", systemImage: "person.circle.fill")
                }
                .tag(3)
        }
        .accentColor(.accent)
    }
}

struct SplashScreenView: View {
    
    @State private var isActive = false
    @State private var size = 0.8
    @State private var opacity = 0.5
    
    var body: some View {
        if isActive {
            MainTabView()
        } else {
            ZStack {

                LinearGradient(
                    gradient: Gradient(colors: [Color.blue, Color.purple]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                VStack(spacing: 20) {
                    Image(systemName: "bitcoinsign.circle.fill")
                        .font(.system(size: 100))
                        .foregroundColor(.white)
                        .scaleEffect(size)
                        .opacity(opacity)
                    
                    Text("Crypto Tracker")
                        .font(.system(size: 40, weight: .bold))
                        .foregroundColor(.white)
                        .opacity(opacity)
                    
                    Text("Відстежуй криптовалюти")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                        .opacity(opacity)
                    
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(1.5)
                        .padding(.top, 30)
                        .opacity(opacity)
                }
            }
            .onAppear {
                withAnimation(.easeIn(duration: 1.2)) {
                    self.size = 1.0
                    self.opacity = 1.0
                }
                
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                    withAnimation {
                        self.isActive = true
                    }
                }
            }
        }
    }
}
