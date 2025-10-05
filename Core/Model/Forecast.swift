import Foundation

struct Forecast: Identifiable, Codable {
    let id: UUID
    let location: Location
    let date: Date
    let aqi: Int
    let maxAQI: Int
    let minAQI: Int
    let pollutants: [Pollutant]
    let temperature: Double?
    let weatherCondition: String?
    
    init(
        id: UUID = UUID(),
        location: Location,
        date: Date,
        aqi: Int,
        maxAQI: Int,
        minAQI: Int,
        pollutants: [Pollutant],
        temperature: Double? = nil,
        weatherCondition: String? = nil
    ) {
        self.id = id
        self.location = location
        self.date = date
        self.aqi = aqi
        self.maxAQI = maxAQI
        self.minAQI = minAQI
        self.pollutants = pollutants
        self.temperature = temperature
        self.weatherCondition = weatherCondition
    }
    
    var qualityLevel: String {
        switch aqi {
        case 0...50: return "Хорошо"
        case 51...100: return "Умеренно"
        case 101...150: return "Нездорово"
        case 151...200: return "Плохо"
        default: return "Опасно"
        }
    }
}
