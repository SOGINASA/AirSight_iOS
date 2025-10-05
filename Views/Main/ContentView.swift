import SwiftUI

struct ContentView: View {
    @State private var selectedTab = 0
    @State private var showSplash = true
    @StateObject private var locationService = LocationService()
    
    var body: some View {
        ZStack {
            if showSplash {
                SplashView()
                    .transition(.opacity)
            } else {
                mainContent
            }
        }
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation {
                    showSplash = false
                }
            }
        }
    }
    
    var mainContent: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Label("Главная", systemImage: "house.fill")
                }
                .tag(0)
                .environmentObject(locationService)  // ← Добавь сюда
            
            DashboardView()
                .tabItem {
                    Label("Дашборд", systemImage: "map.fill")
                }
                .tag(1)
                .environmentObject(locationService)  // ← И сюда
            
            ForecastView()
                .tabItem {
                    Label("Прогноз", systemImage: "cloud.sun.fill")
                }
                .tag(2)
                .environmentObject(locationService)  // ← И сюда
            
            AnalyticsView()
                .tabItem {
                    Label("Аналитика", systemImage: "chart.bar.fill")
                }
                .tag(3)
                .environmentObject(locationService)  // ← И сюда
            
            SettingsView()
                .tabItem {
                    Label("Настройки", systemImage: "gearshape.fill")
                }
                .tag(4)
        }
        .accentColor(Color(red: 0.3, green: 0.5, blue: 1.0))
    }
}
