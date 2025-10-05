import Foundation

struct AirQuality: Identifiable, Codable, Sendable {
    let id: UUID
    let aqi: Int
    let qualityLevel: String
    let timestamp: Date
    let locationName: String
    let pollutants: [Pollutant]
    let temperature: Double?
    let humidity: Double?
    let windSpeed: Double?
    let comfortIndex: Double?
    let weatherSummary: String?
    let weatherDetails: [String]?
    let recommendation: String

    init(
        id: UUID = UUID(),
        aqi: Int,
        qualityLevel: String,
        timestamp: Date = Date(),
        locationName: String,
        pollutants: [Pollutant],
        temperature: Double? = nil,
        humidity: Double? = nil,
        windSpeed: Double? = nil,
        comfortIndex: Double? = nil,
        weatherSummary: String? = nil,
        weatherDetails: [String]? = nil,
        recommendation: String = ""
    ) {
        self.id = id
        self.aqi = aqi
        self.qualityLevel = qualityLevel
        self.timestamp = timestamp
        self.locationName = locationName
        self.pollutants = pollutants
        self.temperature = temperature
        self.humidity = humidity
        self.windSpeed = windSpeed
        self.comfortIndex = comfortIndex
        self.weatherSummary = weatherSummary
        self.weatherDetails = weatherDetails
        self.recommendation = recommendation
    }
}
