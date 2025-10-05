import SwiftUI

struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @EnvironmentObject var locationService: LocationService
    
    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()
                
                ScrollView {
                    VStack(spacing: 24) {
                        VStack(spacing: 16) {
                            NavigationLink(destination: NotificationSettingsView(viewModel: viewModel)) {
                                settingsRow(
                                    icon: "bell.fill",
                                    title: "Уведомления",
                                    subtitle: viewModel.notificationsEnabled ? "Включены" : "Выключены",
                                    color: .blue
                                )
                            }
                            
                            NavigationLink(destination: LocationSettingsView(viewModel: viewModel)) {
                                settingsRow(
                                    icon: "location.fill",
                                    title: "Местоположение",
                                    subtitle: "\(viewModel.favoriteLocations.count) избранных",
                                    color: .green
                                )
                            }
                            
                            Toggle(isOn: $viewModel.darkModeEnabled) {
                                HStack {
                                    Image(systemName: "moon.fill")
                                        .foregroundColor(.purple)
                                        .frame(width: 40)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Темная тема")
                                            .foregroundColor(.white)
                                        
                                        Text("Автоматическая")
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                }
                            }
                            .toggleStyle(SwitchToggleStyle(tint: .blue))
                            .padding()
                            .background(Color.white.opacity(0.1))
                            .cornerRadius(12)
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Хранилище")
                                .font(.headline)
                                .foregroundColor(.white)
                                .padding(.horizontal)
                            
                            VStack(spacing: 16) {
                                HStack {
                                    Image(systemName: "externaldrive.fill")
                                        .foregroundColor(.orange)
                                        .frame(width: 40)
                                    
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text("Размер кэша")
                                            .foregroundColor(.white)
                                        
                                        Text(viewModel.cacheSize)
                                            .font(.caption)
                                            .foregroundColor(.gray)
                                    }
                                    
                                    Spacer()
                                    
                                    Button("Очистить") {
                                        viewModel.clearCache()
                                    }
                                    .foregroundColor(.red)
                                }
                                .padding()
                                .background(Color.white.opacity(0.1))
                                .cornerRadius(12)
                            }
                            .padding(.horizontal)
                        }
                        
                        VStack(spacing: 16) {
                            NavigationLink(destination: AboutView()) {
                                settingsRow(
                                    icon: "info.circle.fill",
                                    title: "О приложении",
                                    subtitle: "Версия 1.0.0",
                                    color: .blue
                                )
                            }
                            
                            Link(destination: URL(string: "https://github.com/airsight")!) {
                                settingsRow(
                                    icon: "arrow.up.forward.square.fill",
                                    title: "GitHub",
                                    subtitle: "Исходный код",
                                    color: .gray
                                )
                            }
                            
                            Link(destination: URL(string: "https://www.nasa.gov/tempo")!) {
                                settingsRow(
                                    icon: "link",
                                    title: "NASA TEMPO",
                                    subtitle: "Узнать больше",
                                    color: .blue
                                )
                            }
                        }
                        .padding(.horizontal)
                        
                        VStack(alignment: .center, spacing: 8) {
                            Text("AirSight")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                            Text("NASA Space Apps Challenge 2025")
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Text("Петропавловск, Казахстан")
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                        .padding(.top, 20)
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Настройки")
            .navigationBarTitleDisplayMode(.large)
        }
    }
    
    func settingsRow(icon: String, title: String, subtitle: String, color: Color) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .foregroundColor(.white)
                
                Text(subtitle)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.gray)
                .font(.caption)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}
