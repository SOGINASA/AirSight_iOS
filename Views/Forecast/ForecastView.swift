import SwiftUI

struct ForecastView: View {
    @StateObject private var viewModel = ForecastViewModel()
    @EnvironmentObject var locationService: LocationService

    var body: some View {
        NavigationStack {
            ZStack {
                GradientBackground()

                ScrollView {
                    VStack(spacing: 24) {
                        if let location = locationService.currentLocation {
                            locationHeader(location)
                        }

                        if viewModel.isLoading {
                            LoadingView().frame(height: 300)
                        } else if let error = viewModel.errorMessage {
                            ErrorView(message: error) {
                                Task {
                                    if let location = locationService.currentLocation {
                                        await viewModel.loadForecast(for: location)
                                    }
                                }
                            }
                        } else {
                            if let weatherForecast = viewModel.weatherForecast {
                                weatherSection(weatherForecast)
                            }

                            if !viewModel.forecasts.isEmpty {
                                airQualityForecastSection
                            }
                        }
                    }
                    .padding(.vertical)
                }
            }
            .navigationTitle("Прогноз")
            .navigationBarTitleDisplayMode(.large)
            .task {
                if let location = locationService.currentLocation {
                    await viewModel.loadForecast(for: location)
                }
            }
            .refreshable {
                if let location = locationService.currentLocation {
                    await viewModel.loadForecast(for: location)
                }
            }
        }
    }

    func locationHeader(_ location: Location) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(location.name)
                    .font(.title2).fontWeight(.bold).foregroundColor(.white)
                Text("Прогноз на 5 дней").font(.subheadline).foregroundColor(.gray)
            }
            Spacer()
            Image(systemName: "location.fill").foregroundColor(Color(red: 0.3, green: 0.5, blue: 1.0))
        }
        .padding(.horizontal)
    }

    func weatherSection(_ weather: WeatherForecast) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Погода").font(.headline).foregroundColor(.white).padding(.horizontal)
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(weather.days) { day in
                        WeatherDayCard(day: day)
                    }
                }.padding(.horizontal)
            }
        }
    }

    var airQualityForecastSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Качество воздуха").font(.headline).foregroundColor(.white)
                Spacer()
                Text("AQI прогноз").font(.caption).foregroundColor(.gray)
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(viewModel.forecasts) { forecast in
                        AirQualityDayCard(forecast: forecast)
                    }
                }
                .padding(.horizontal)
            }

            if !viewModel.forecasts.isEmpty {
                HourlyChart(forecasts: viewModel.forecasts).padding(.horizontal)
            }

            VStack(spacing: 12) {
                ForEach(viewModel.forecasts) { forecast in
                    AirQualityDetailCard(forecast: forecast)
                }
            }
            .padding(.horizontal)
        }
    }
}

struct WeatherDayCard: View {
    let day: DayWeather

    var body: some View {
        VStack(spacing: 12) {
            Text(day.date.formatted(.dateTime.weekday(.abbreviated))).font(.headline).foregroundColor(.white)
            Text(day.date.formatted(.dateTime.day().month())).font(.caption).foregroundColor(.gray)
            Image(systemName: weatherIcon(for: day.icon))
                .font(.system(size: 40))
                .foregroundColor(weatherColor(for: day.icon))
            Text(day.description)
                .font(.caption).foregroundColor(.gray)
                .multilineTextAlignment(.center).frame(width: 100)

            HStack(spacing: 4) {
                Text("\(Int(day.tempMax))°").font(.title3).fontWeight(.bold).foregroundColor(.white)
                Text("/").foregroundColor(.gray)
                Text("\(Int(day.tempMin))°").font(.caption).foregroundColor(.gray)
            }

            Divider().background(Color.white.opacity(0.2))

            HStack(spacing: 12) {
                VStack(spacing: 4) {
                    Image(systemName: "humidity").font(.caption)
                        .foregroundColor(Color(red: 0.3, green: 0.5, blue: 1.0))
                    Text("\(day.humidity)%").font(.caption2).foregroundColor(.white)
                }
                VStack(spacing: 4) {
                    Image(systemName: "wind").font(.caption)
                        .foregroundColor(Color(red: 0.3, green: 0.5, blue: 1.0))
                    Text("\(Int(day.windSpeed)) м/с").font(.caption2).foregroundColor(.white)
                }
            }
        }
        .padding()
        .frame(width: 140)
        .background(Color.white.opacity(0.1))
        .cornerRadius(16)
    }

    func weatherIcon(for iconCode: String) -> String {
        switch iconCode {
        case "01d": return "sun.max.fill"
        case "02d": return "cloud.sun.fill"
        case "03d": return "cloud.fill"
        case "04d": return "smoke.fill"
        case "09d": return "cloud.rain.fill"
        case "10d": return "cloud.sun.rain.fill"
        case "11d": return "cloud.bolt.rain.fill"
        case "13d": return "snow"
        case "50d": return "cloud.fog.fill"
        default:    return "cloud.fill"
        }
    }

    func weatherColor(for iconCode: String) -> Color {
        switch iconCode {
        case "01d": return .yellow
        case "02d", "03d": return .gray
        case "09d", "10d": return Color(red: 0.3, green: 0.5, blue: 1.0)
        case "11d": return .orange
        case "13d": return .white
        default: return .gray
        }
    }
}

struct AirQualityDayCard: View {
    let forecast: Forecast

    var body: some View {
        VStack(spacing: 12) {
            Text(forecast.date.formatted(.dateTime.weekday(.abbreviated)))
                .font(.headline).foregroundColor(.white)
            Text(forecast.date.formatted(.dateTime.day().month()))
                .font(.caption).foregroundColor(.gray)

            ZstackCircle(aqi: forecast.aqi)

            Text(forecast.qualityLevel).font(.caption).foregroundColor(.gray)

            HStack(spacing: 4) {
                Image(systemName: "arrow.up").font(.caption2).foregroundColor(.red)
                Text("\(forecast.maxAQI)").font(.caption2).foregroundColor(.white)
                Image(systemName: "arrow.down").font(.caption2).foregroundColor(.green)
                Text("\(forecast.minAQI)").font(.caption2).foregroundColor(.white)
            }
        }
        .padding()
        .frame(width: 120)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }

    struct ZstackCircle: View {
        let aqi: Int
        var body: some View {
            ZStack {
                Circle().fill(aqiGradient(aqi)).frame(width: 70, height: 70)
                VStack(spacing: 2) {
                    Text("\(aqi)").font(.title2).fontWeight(.bold).foregroundColor(.white)
                    Text("AQI").font(.caption2).foregroundColor(.white.opacity(0.8))
                }
            }
        }
        func aqiGradient(_ aqi: Int) -> LinearGradient {
            let colors: [Color]
            switch aqi {
            case 0...50:     colors = [.green, .green.opacity(0.7)]
            case 51...100:   colors = [.yellow, .yellow.opacity(0.7)]
            case 101...150:  colors = [.orange, .orange.opacity(0.7)]
            case 151...200:  colors = [.red, .red.opacity(0.7)]
            default:         colors = [.purple, .purple.opacity(0.7)]
            }
            return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
        }
    }
}

struct AirQualityDetailCard: View {
    let forecast: Forecast

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text(forecast.date.formatted(.dateTime.weekday().day().month()))
                    .font(.headline).foregroundColor(.white)
                Spacer()
                HStack(spacing: 4) {
                    Circle().fill(aqiColor(forecast.aqi)).frame(width: 12, height: 12)
                    Text(forecast.qualityLevel).font(.subheadline).foregroundColor(.gray)
                }
            }

            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("AQI").font(.caption).foregroundColor(.gray)
                    Text("\(forecast.aqi)").font(.title2).fontWeight(.bold).foregroundColor(aqiColor(forecast.aqi))
                }

                Divider().frame(height: 40)

                ForEach(forecast.pollutants.prefix(3)) { pollutant in
                    VStack(spacing: 4) {
                        Text(pollutant.type.rawValue).font(.caption2).foregroundColor(.gray)
                        Text("\(Int(pollutant.value))").font(.caption).fontWeight(.semibold).foregroundColor(.white)
                        Circle().fill(color(for: pollutant.level)).frame(width: 6, height: 6)
                    }
                }
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }

    private func aqiColor(_ aqi: Int) -> Color {
        switch aqi {
        case 0...50: return .green
        case 51...100: return .yellow
        case 101...150: return .orange
        case 151...200: return .red
        default: return .purple
        }
    }

    private func color(for level: PollutantLevel) -> Color {
        switch level {
        case .good: return .green
        case .moderate: return .yellow
        case .unhealthy: return .orange
        case .hazardous: return .red
        }
    }
}
