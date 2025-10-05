import SwiftUI

extension Color {
    static let airGood         = Color.green
    static let airModerate     = Color.yellow
    static let airUnhealthy    = Color.orange
    static let airVeryUnhealthy = Color.red
    static let airHazardous    = Color.purple

    static let backgroundPrimary   = Color(red: 0.1,  green: 0.1,  blue: 0.2)
    static let backgroundSecondary = Color(red: 0.05, green: 0.15, blue: 0.3)
    static let backgroundTertiary  = Color(red: 0.1,  green: 0.2,  blue: 0.4)

    static func aqiColor(for aqi: Int) -> Color {
        switch aqi {
        case 0...50:     return .airGood
        case 51...100:   return .airModerate
        case 101...150:  return .airUnhealthy
        case 151...200:  return .airVeryUnhealthy
        default:         return .airHazardous
        }
    }

    static func pollutantColor(for level: PollutantLevel) -> Color {
        switch level {
        case .good:       return .airGood
        case .moderate:   return .airModerate
        case .unhealthy:  return .airUnhealthy
        case .hazardous:  return .airHazardous
        }
    }
}

extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:  (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:  (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:  (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default: (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(.sRGB, red: Double(r)/255, green: Double(g)/255, blue: Double(b)/255, opacity: Double(a)/255)
    }
}
