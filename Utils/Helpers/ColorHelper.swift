import SwiftUI
import Foundation

struct ColorHelper {
    
    // совместимость со старым названием
    typealias PollutantCode = PollutantType

    // MARK: - AQI (фон и градиенты)

    static func aqiColor(for aqi: Int) -> Color {
        switch aqi {
        case 0...50:     return Color(red: 0.0,  green: 0.9,  blue: 0.0)   // green
        case 51...100:   return Color(red: 1.0,  green: 1.0,  blue: 0.0)   // yellow
        case 101...150:  return Color(red: 1.0,  green: 0.65, blue: 0.0)   // orange
        case 151...200:  return Color(red: 1.0,  green: 0.0,  blue: 0.0)   // red
        case 201...300:  return Color(red: 0.5,  green: 0.0,  blue: 0.5)   // purple
        default:         return Color(red: 0.5,  green: 0.0,  blue: 0.0)   // dark red
        }
    }

    static func aqiGradient(for aqi: Int) -> LinearGradient {
        let colors: [Color]
        switch aqi {
        case 0...50:     colors = [.green,  .green.opacity(0.7)]
        case 51...100:   colors = [.yellow, .yellow.opacity(0.7)]
        case 101...150:  colors = [.orange, .orange.opacity(0.7)]
        case 151...200:  colors = [.red,    .red.opacity(0.7)]
        default:         colors = [.purple, .purple.opacity(0.7)]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    static func backgroundGradient(for aqi: Int) -> LinearGradient {
        let dim = Color(red: 0.1, green: 0.1, blue: 0.2)
        let base: [Color]
        switch aqi {
        case 0...50:     base = [Color.green.opacity(0.3),  dim]
        case 51...100:   base = [Color.yellow.opacity(0.3), dim]
        case 101...150:  base = [Color.orange.opacity(0.3), dim]
        case 151...200:  base = [Color.red.opacity(0.3),    dim]
        default:         base = [Color.purple.opacity(0.3), dim]
        }
        return LinearGradient(colors: base, startPoint: .topLeading, endPoint: .bottomTrailing)
    }

    // MARK: - Pollutants (всё под новые модели: AQILevel / PollutantCode)

    /// Цвет по уровню загрязнителя (используем AQILevel из модели).
    static func pollutantLevelColor(for level: AQILevel) -> Color {
        switch level {
        case .excellent, .good:   return .green
        case .moderate:           return .yellow
        case .unhealthy:          return .orange
        case .veryUnhealthy,
             .hazardous:          return .red
        case .unknown:            return .gray
        }
    }

    /// Цвет по типу и значению загрязнителя. Никаких `Pollutant(type:value:)`,
    /// чтобы не конфликтовать с `Decodable.init(from:)`.
    static func pollutantColor(for type: PollutantCode, value: Double) -> Color {
        let level: AQILevel

        switch type {
        case .no2:
            if value <= 40 { level = .good }
            else if value <= 90 { level = .moderate }
            else if value <= 120 { level = .unhealthy }
            else { level = .hazardous }

        case .pm25:
            if value <= 12 { level = .good }
            else if value <= 35 { level = .moderate }
            else if value <= 55 { level = .unhealthy }
            else { level = .hazardous }

        case .o3:
            if value <= 100 { level = .good }
            else if value <= 160 { level = .moderate }
            else if value <= 200 { level = .unhealthy }
            else { level = .hazardous }

        case .pm10:
            if value <= 50 { level = .good }
            else if value <= 100 { level = .moderate }
            else if value <= 150 { level = .unhealthy }
            else { level = .hazardous }

        case .co:
            // значения для CO в мг/м³ — оставим условные пороги для UI
            if value <= 2.0 { level = .good }
            else if value <= 5.0 { level = .moderate }
            else if value <= 8.0 { level = .unhealthy }
            else { level = .hazardous }

        // на случай, если ты добавишь другие коды (bc, oc, so2, hcho и т.п.)
        default:
            level = .unknown
        }

        return pollutantLevelColor(for: level)
    }
}
