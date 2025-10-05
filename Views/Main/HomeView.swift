import SwiftUI
import CoreLocation
import UIKit

extension UIApplication {
    static func openAppSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString),
              UIApplication.shared.canOpenURL(url) else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }
}

struct HomeView: View {
    @StateObject private var viewModel: HomeViewModel = HomeViewModel()
    @EnvironmentObject var locationService: LocationService
    @State private var showLocationPicker = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                if let airQuality = viewModel.currentAirQuality {
                    AQIGradientBackground(aqi: airQuality.aqi)
                } else {
                    GradientBackground()
                }
                
                ScrollView {
                    VStack(spacing: 24) {
                        contentBasedOnAuthStatus
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("AirSight")
            .navigationBarTitleDisplayMode(.large)
            .onAppear {
                if locationService.authorizationStatus == .notDetermined {
                    locationService.requestLocation()
                } else if locationService.authorizationStatus == .authorizedWhenInUse ||
                          locationService.authorizationStatus == .authorizedAlways {
                    if locationService.currentLocation == nil {
                        locationService.requestLocation()
                    }
                }
            }
            .onChange(of: locationService.currentLocation) { _, newLocation in
                if let location = newLocation, viewModel.currentAirQuality == nil {
                    Task {
                        await viewModel.loadData(for: location)
                    }
                }
            }
            .refreshable {
                if let location = locationService.currentLocation {
                    await viewModel.refresh(for: location)
                }
            }
        }
    }
    
    @ViewBuilder
    var contentBasedOnAuthStatus: some View {
        switch locationService.authorizationStatus {
        case .denied, .restricted:
            noPermissionState
            
        case .notDetermined:
            requestPermissionState
            
        case .authorizedWhenInUse, .authorizedAlways:
            if let location = locationService.currentLocation {
                locationButton(location)
                
                if viewModel.isLoading {
                    LoadingView().frame(height: 300)
                } else if let error = viewModel.errorMessage {
                    ErrorView(message: error) {
                        Task {
                            await viewModel.refresh(for: location)
                        }
                    }
                } else if let airQuality = viewModel.currentAirQuality {
                    currentAQISection(airQuality)
                    pollutantsSection(airQuality)
                    weatherSection(airQuality)
                    recommendationSection(airQuality)
                }
            } else {
                loadingLocationState
            }
            
        @unknown default:
            emptyState
        }
    }
    
    func locationButton(_ location: Location) -> some View {
        Button(action: { showLocationPicker = true }) {
            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(Color(red: 0.3, green: 0.5, blue: 1.0))
                
                Text(location.name)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                
                Image(systemName: "chevron.down")
                    .foregroundColor(.gray)
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
        }
    }
    
    func currentAQISection(_ airQuality: AirQuality) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 20)
                    .frame(width: 200, height: 200)
                
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.white.opacity(0.3), .white.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 180, height: 180)
                
                VStack(spacing: 8) {
                    Text("\(airQuality.aqi)")
                        .font(.system(size: 64, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text("AQI")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            Text(airQuality.qualityLevel)
                .font(.title2)
                .fontWeight(.semibold)
                .foregroundColor(.white)
            
            Text("Обновлено: \(airQuality.timestamp.formatted(date: .omitted, time: .shortened))")
                .font(.caption)
                .foregroundColor(.white.opacity(0.7))
        }
        .padding()
    }
    
    func pollutantsSection(_ airQuality: AirQuality) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Загрязнители воздуха")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            ForEach(airQuality.pollutants) { pollutant in
                PollutantRowView(pollutant: pollutant)
                    .padding(.horizontal)
            }
        }
    }
    
    func weatherSection(_ airQuality: AirQuality) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Погодные условия")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            HStack(spacing: 20) {
                if let temp = airQuality.temperature {
                    weatherCard(icon: "thermometer", value: "\(Int(temp))°C", label: "Температура")
                }
                
                if let humidity = airQuality.humidity {
                    weatherCard(icon: "humidity", value: "\(Int(humidity))%", label: "Влажность")
                }
                
                if let wind = airQuality.windSpeed {
                    weatherCard(icon: "wind", value: "\(Int(wind)) м/с", label: "Ветер")
                }
            }
            .padding(.horizontal)
        }
    }
    
    func weatherCard(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(Color(red: 0.3, green: 0.5, blue: 1.0))
            
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
            
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
    
    func recommendationSection(_ airQuality: AirQuality) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(systemName: "lightbulb.fill")
                    .foregroundColor(.yellow)
                
                Text("Рекомендации")
                    .font(.headline)
                    .foregroundColor(.white)
            }
            
            Text(airQuality.recommendation)
                .font(.body)
                .foregroundColor(.white.opacity(0.9))
                .lineSpacing(6)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
        .padding(.horizontal)
    }
    
    var requestPermissionState: some View {
        VStack(spacing: 20) {
            Image(systemName: "location.circle")
                .font(.system(size: 60))
                .foregroundColor(Color(red: 0.3, green: 0.5, blue: 1.0))
            
            Text("Разрешите доступ к местоположению")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Для отображения качества воздуха в вашем регионе необходим доступ к геолокации")
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Разрешить") {
                locationService.requestLocation()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxHeight: .infinity)
        .padding()
    }
    
    var loadingLocationState: some View {
        VStack(spacing: 20) {
            ProgressView()
                .scaleEffect(1.5)
            
            Text("Определяем местоположение...")
                .font(.headline)
                .foregroundColor(.white)
        }
        .frame(maxHeight: .infinity)
        .padding()
    }
    
    var noPermissionState: some View {
        VStack(spacing: 20) {
            Image(systemName: "location.slash")
                .font(.system(size: 60))
                .foregroundColor(.red)
            
            Text("Нет доступа к геолокации")
                .font(.headline)
                .foregroundColor(.white)
            
            Text("Разрешите доступ к местоположению в настройках, чтобы получать данные о воздухе")
                .font(.caption)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button("Открыть настройки") {
                UIApplication.openAppSettings()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxHeight: .infinity)
        .padding()
    }
    
    var emptyState: some View {
        VStack(spacing: 20) {
            Image(systemName: "location.slash.fill")
                .font(.system(size: 60))
                .foregroundColor(.gray)
            
            Text("Местоположение не определено")
                .font(.headline)
                .foregroundColor(.white)
            
            Button("Определить местоположение") {
                locationService.requestLocation()
            }
            .buttonStyle(.borderedProminent)
        }
        .frame(maxHeight: .infinity)
        .padding()
    }
}
