import Foundation

// MARK: - Типы загрязнителей (единые для всего приложения)
enum PollutantType: String, Codable, CaseIterable, Hashable {
    case no2  = "NO₂"
    case pm25 = "PM2.5"
    case o3   = "O₃"
    case hcho = "HCHO"
    case pm10 = "PM10"
    case co   = "CO"

    var unit: String {
        switch self {
        case .co:   return "мг/м³"
        default:    return "мкг/м³"
        }
    }

    var icon: String {
        switch self {
        case .no2:  return "smoke.fill"
        case .pm25: return "aqi.medium"
        case .o3:   return "sun.haze.fill"
        case .hcho: return "waveform.path.ecg"
        case .pm10: return "cloud.fill"
        case .co:   return "lungs.fill"
        }
    }
}

// MARK: - Уровни для UI
enum PollutantLevel: String, Codable {
    case good       = "Хорошо"
    case moderate   = "Умеренно"
    case unhealthy  = "Нездорово"
    case hazardous  = "Опасно"
}

// MARK: - Модель загрязнителя
struct Pollutant: Identifiable, Codable, Hashable {
    let id: UUID
    let type: PollutantType
    let value: Double
    let timestamp: Date

    init(id: UUID = UUID(), type: PollutantType, value: Double, timestamp: Date = Date()) {
        self.id = id
        self.type = type
        self.value = value
        self.timestamp = timestamp
    }

    var unit: String { type.unit }

    // Пороговые значения (простая подборка для UX, как обсуждали)
    var level: PollutantLevel {
        switch type {
        case .no2:
            if value <= 40  { return .good }
            if value <= 90  { return .moderate }
            if value <= 120 { return .unhealthy }
            return .hazardous
        case .pm25:
            if value <= 12  { return .good }
            if value <= 35  { return .moderate }
            if value <= 55  { return .unhealthy }
            return .hazardous
        case .o3:
            if value <= 100 { return .good }
            if value <= 160 { return .moderate }
            if value <= 200 { return .unhealthy }
            return .hazardous
        case .hcho:
            if value <= 30  { return .good }
            if value <= 60  { return .moderate }
            if value <= 100 { return .unhealthy }
            return .hazardous
        case .pm10:
            if value <= 50  { return .good }
            if value <= 100 { return .moderate }
            if value <= 150 { return .unhealthy }
            return .hazardous
        case .co:
            if value <= 2   { return .good }       // мг/м³
            if value <= 5   { return .moderate }
            if value <= 10  { return .unhealthy }
            return .hazardous
        }
    }
}
