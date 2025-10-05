import Foundation

// MARK: - Уровень AQI для UI
enum AQILevel: String, Codable {
    case excellent, good, moderate, unhealthy, veryUnhealthy, hazardous, unknown

    var text: String {
        switch self {
        case .excellent:     return "Отличное"
        case .good:          return "Хорошее"
        case .moderate:      return "Умеренное"
        case .unhealthy:     return "Плохое"
        case .veryUnhealthy: return "Очень плохое"
        case .hazardous:     return "Опасное"
        case .unknown:       return "Нет данных"
        }
    }
}

enum AQICalculator {

    static func mapPollutionScoreToAQI(_ score: Double?) -> Int {
        let s = score ?? 45.0
        let aqi = Int((s * 2.2).rounded())
        return Swift.max(0, Swift.min(300, aqi))
    }

    static func level(for aqi: Int) -> AQILevel {
        switch aqi {
        case 0...50:      return .excellent
        case 51...100:    return .good
        case 101...150:   return .moderate
        case 151...200:   return .unhealthy
        case 201...300:   return .veryUnhealthy
        default:          return .hazardous
        }
    }

    // переименовали max -> cap, убрали конфликт с глобальной функцией max()
    static func percentage(value: Double, cap: Double) -> Int {
        guard cap > 0 else { return 0 }
        let p = (value / cap) * 100.0
        let clamped = Swift.max(0.0, Swift.min(100.0, p))
        return Int(clamped.rounded())
    }

    static func pollutantLevel(value: Double, cap: Double) -> PollutantLevel {
        let p = (value / cap) * 100.0
        switch p {
        case ..<33:   return .good
        case ..<66:   return .moderate
        case ..<100:  return .unhealthy
        default:      return .hazardous
        }
    }
}
