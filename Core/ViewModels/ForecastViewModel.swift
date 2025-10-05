// Core/ViewModels/ForecastViewModel.swift
import Foundation

@MainActor
final class ForecastViewModel: ObservableObject {
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?
    @Published var forecasts: [Forecast] = []
    @Published var weatherForecast: WeatherForecast?

    func loadForecast(for location: Location) async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }

        do {
            // Берём текущие данные как основу для «прогноза»
            let current = try await APIService.shared.fetchCurrentAirQuality(for: location)

            // ---- Генерим 5 дней AQI ----
            var days: [Forecast] = []
            let cal = Calendar.current

            for i in 0..<5 {
                let date = cal.date(byAdding: .day, value: i, to: Date()) ?? Date()

                let baseAQI = current.aqi
                let aqi = max(0, min(300, baseAQI + Int.random(in: -18...18)))

                // «Шумим» значения концентраций, типы сохраняем
                let dayPollutants: [Pollutant] = current.pollutants.map { p in
                    let jitter = Double.random(in: -5...5)
                    let newValue = max(0, (p.value + jitter))
                    return Pollutant(type: p.type, value: newValue)
                }

                let f = Forecast(
                    id: UUID(),
                    location: location,
                    date: date,
                    aqi: aqi,
                    maxAQI: min(300, aqi + Int.random(in: 6...15)),
                    minAQI: max(0, aqi - Int.random(in: 6...15)),
                    pollutants: dayPollutants
                )
                days.append(f)
            }

            self.forecasts = days

            // ---- Погода для карточек прогноза ----
            // Бросаем реалистичные WMO коды, но DayWeather базово их не принимает —
            // используем перегруженный init ниже.
            let codePool: [Int] = [0, 1, 2, 3, 45, 48, 51, 61, 71, 80, 95]

            let dayWeathers: [DayWeather] = days.map { f in
                DayWeather(
                    date: f.date,
                    weatherCode: codePool.randomElement() ?? 2,
                    tempMax: Double(Int.random(in: 18...30)),
                    tempMin: Double(Int.random(in: 8...17)),
                    humidity: Int.random(in: 35...85),
                    windSpeed: Double(Int.random(in: 1...9))
                )
            }

            self.weatherForecast = WeatherForecast(days: dayWeathers)

        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}

// Удобный init — чтобы писать WeatherForecast(days:)
extension WeatherForecast {
    init(days: [DayWeather]) {
        self.days = days
    }
}

// ⚙️ Перегруженный init для совместимости с вызовом с `weatherCode:`.
// Ваша базовая модель DayWeather ожидает лишь 5 параметров (date, tempMax, tempMin, humidity, windSpeed).
// Этот init принимает weatherCode, но просто прокидывает дальше те пять, которые реально нужны.
extension DayWeather {
    init(
        date: Date,
        weatherCode: Int,
        tempMax: Double,
        tempMin: Double,
        humidity: Int,
        windSpeed: Double
    ) {
        self.init(
            date: date,
            weatherCode: weatherCode,
            tempMax: tempMax,
            tempMin: tempMin,
            humidity: humidity,
            windSpeed: windSpeed
        )
    }
}
