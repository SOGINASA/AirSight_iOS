import Foundation

// MARK: - RAW API (как отдаёт сервер)
private struct RawResponse: Decodable {
    let status: String?
    let environment_comfort_index: Double?
    let pollution: RawPollution?
    let weather: RawWeather?
}

private struct RawPollution: Decodable {
    let pollution_score: Double?
    let description: String?
    let type: String?
    let metrics: [RawMetric]?
}

private struct RawMetric: Decodable {
    let variable: String
    let full_name: String?
    let r2: Double?
    let rmse: Double?
    let relativeMAE: Double?
    let samples: Int?
    let within10Percent: Double?

    enum CodingKeys: String, CodingKey {
        case variable
        case full_name
        case r2 = "R2"
        case rmse = "RMSE"
        case relativeMAE = "Relative_MAE_%"
        case samples = "Samples"
        case within10Percent = "Within_10%_%"
    }
}

private struct RawWeather: Decodable {
    let description: String?
    let details: [String]?
    let humidity: Double?
    let predicted_temperature: Double?
    let type: String?
}

// MARK: - API Service

final class APIService: @unchecked Sendable {
    static let shared = APIService()
    private init() {}

    private let session: URLSession = {
        let conf = URLSessionConfiguration.default
        conf.timeoutIntervalForRequest = 20
        conf.waitsForConnectivity = true
        return URLSession(configuration: conf)
    }()

    /// Основной метод: получить нормализованные данные AirQuality
    func fetchCurrentAirQuality(for locationName: String? = nil) async throws -> AirQuality {
        let url = URL(string: "https://korolevst.supertest.beast-inside.kz/air/example")!
        let (data, response) = try await session.data(from: url)

        guard let http = response as? HTTPURLResponse, (200..<300).contains(http.statusCode) else {
            throw URLError(.badServerResponse)
        }

        let decoder = JSONDecoder()
        let raw = try decoder.decode(RawResponse.self, from: data)
        return normalize(raw: raw, locationName: locationName ?? "Петропавловск")
    }

    /// Удобный оверлоад для вашей модели Location
    func fetchCurrentAirQuality(for location: Location) async throws -> AirQuality {
        try await fetchCurrentAirQuality(for: location.name)
    }
}

// MARK: - Normalization

private extension APIService {

    func mapPollutionScoreToAQI(_ score: Double?) -> Int {
        let s = score ?? 45.0
        let aqi = Int(round(s * 2.2))          // 0…100 -> ~0…220
        return max(0, min(300, aqi))
    }

    func levelText(for aqi: Int) -> String {
        switch aqi {
        case ...50:      return "Отличное"
        case 51...100:   return "Хорошее"
        case 101...150:  return "Умеренное"
        case 151...200:  return "Плохое"
        case 201...300:  return "Очень плохое"
        default:         return "Опасное"
        }
    }

    func normalize(raw: RawResponse, locationName: String) -> AirQuality {
        // AQI
        let aqi = mapPollutionScoreToAQI(raw.pollution?.pollution_score)
        let qText = levelText(for: aqi)

        // Индексация метрик
        var byVar: [String: RawMetric] = [:]
        raw.pollution?.metrics?.forEach { byVar[$0.variable.uppercased()] = $0 }

        // Прокси-значения из RMSE (для красивых карточек, как на вебе)
        func proxy(_ key: String, multiplier: Double, fallback: Double) -> Double {
            if let m = byVar[key], let rmse = m.rmse {
                return max(0.0, rmse * multiplier)
            }
            return fallback
        }

        // Значения
        let pm25 = proxy("PM25",      multiplier: 1.0e9, fallback: 18.0)
        let no2  = proxy("NO2SMASS",  multiplier: 1.0e9, fallback: 24.0)
        let o3   = proxy("O3SMASS",   multiplier: 1.0e9, fallback: 95.0)
        let co   = proxy("COSMASS",   multiplier: 1.0e9, fallback: 0.8)
        let pm10 = proxy("DUSMASS25", multiplier: 1.0e9, fallback: 32.0)
        let hcho = 22.0 // в API нет, оставим безопасный фоллбек

        // Округление для UI
        let pollutants: [Pollutant] = [
            Pollutant(type: .pm25, value: (pm25 * 10).rounded() / 10),
            Pollutant(type: .no2,  value: (no2  * 10).rounded() / 10),
            Pollutant(type: .o3,   value: (o3   * 10).rounded() / 10),
            Pollutant(type: .co,   value: (co   * 100).rounded() / 100),
            Pollutant(type: .pm10, value: (pm10 * 10).rounded() / 10),
            Pollutant(type: .hcho, value: (hcho * 10).rounded() / 10)
        ]

        // Погода
        let temp = raw.weather?.predicted_temperature
        let hum  = raw.weather?.humidity
        let wind: Double? = nil

        // Рекомендация
        let recommendation: String = {
            switch aqi {
            case ...50:      return "Отлично для прогулок и спорта."
            case 51...100:   return "Можно выходить на улицу."
            case 101...150:  return "Ограничьте активность на улице."
            case 151...200:  return "Избегайте нагрузок, по возможности оставайтесь в помещении."
            default:         return "Опасно выходить на улицу. Оставайтесь дома."
            }
        }()

        return AirQuality(
            aqi: aqi,
            qualityLevel: qText,
            timestamp: Date(),
            locationName: locationName,
            pollutants: pollutants,
            temperature: temp,
            humidity: hum,
            windSpeed: wind,
            comfortIndex: raw.environment_comfort_index,
            weatherSummary: raw.weather?.description,
            weatherDetails: raw.weather?.details,
            recommendation: recommendation
        )
    }
}
