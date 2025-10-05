import SwiftUI

// Локальный лёгкий VM, чтобы убрать конфликт со старым DashboardViewModel
@MainActor
private final class LocalDashboardVM: ObservableObject {
    @Published var isLoading = false
    @Published var airQualityData: [AirQuality] = []
    @Published var selectedLocation: Location?

    func load(locations: [Location]) async {
        isLoading = true
        defer { isLoading = false }

        var result: [AirQuality] = []
        for loc in locations {
            do {
                let aq = try await APIService.shared.fetchCurrentAirQuality(for: loc)
                result.append(aq)
            } catch {
                // проглатываем конкретные ошибки по локациям, показываем то что удалось
            }
        }
        self.airQualityData = result
    }

    func select(_ location: Location) {
        selectedLocation = location
    }
}

struct DashboardView: View {
    @StateObject private var viewModel = LocalDashboardVM()
    @EnvironmentObject var locationService: LocationService
    @State private var showMapFullScreen = false

    private let nearbyLocations = [
        Location(name: "Петропавловск", latitude: 54.8667, longitude: 69.15),
        Location(name: "Нур-Султан", latitude: 51.1694, longitude: 71.4491),
        Location(name: "Кокшетау", latitude: 53.2872, longitude: 69.3978)
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                ScrollView {
                    VStack(spacing: 20) {
                        if
                            let selected = viewModel.selectedLocation,
                            let air = viewModel.airQualityData.first(where: { $0.locationName == selected.name })
                        {
                            AQICardView(airQuality: air)
                                .padding(.horizontal)
                        }

                        // Карта
                        VStack(alignment: .leading, spacing: 12) {
                            HStack {
                                Text("Карта качества воздуха")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Spacer()
                                Button {
                                    showMapFullScreen = true
                                } label: {
                                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                                        .foregroundColor(.blue)
                                }
                            }
                            .padding(.horizontal)

                            if !viewModel.airQualityData.isEmpty {
                                MapView(
                                    locations: viewModel.airQualityData,
                                    selectedLocation: $viewModel.selectedLocation
                                )
                                .frame(height: 250)
                                .cornerRadius(16)
                                .padding(.horizontal)
                            }
                        }

                        if
                            let selected = viewModel.selectedLocation,
                            let air = viewModel.airQualityData.first(where: { $0.locationName == selected.name })
                        {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Загрязнители")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                    .padding(.horizontal)

                                ForEach(air.pollutants) { p in
                                    PollutantRowView(pollutant: p)
                                        .padding(.horizontal)
                                }
                            }

                            weatherInfo(air)
                        }
                    }
                    .padding(.vertical)
                }

                if viewModel.isLoading {
                    LoadingView()
                }
            }
            .navigationTitle("Дашборд")
            .navigationBarTitleDisplayMode(.large)
            .task {
                await viewModel.load(locations: nearbyLocations)
                if let first = nearbyLocations.first {
                    viewModel.select(first)
                }
            }
            .sheet(isPresented: $showMapFullScreen) {
                NavigationStack {
                    MapView(
                        locations: viewModel.airQualityData,
                        selectedLocation: $viewModel.selectedLocation
                    )
                    .navigationTitle("Карта")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        ToolbarItem(placement: .navigationBarTrailing) {
                            Button("Готово") {
                                showMapFullScreen = false
                            }
                        }
                    }
                }
            }
        }
    }

    // MARK: - Subviews

    private func weatherInfo(_ airQuality: AirQuality) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Погодные условия")
                .font(.headline)
                .foregroundColor(.white)

            HStack(spacing: 20) {
                if let t = airQuality.temperature {
                    weatherItem(icon: "thermometer", value: "\(Int(t))°C", label: "Температура")
                }
                if let h = airQuality.humidity {
                    weatherItem(icon: "humidity", value: "\(Int(h))%", label: "Влажность")
                }
                if let w = airQuality.windSpeed {
                    weatherItem(icon: "wind", value: "\(Int(w)) м/с", label: "Ветер")
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
        .padding(.horizontal)
    }

    private func weatherItem(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.blue)
            Text(value)
                .font(.headline)
                .foregroundColor(.white)
            Text(label)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity)
    }
}

