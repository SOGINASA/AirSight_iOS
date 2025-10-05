import Foundation

struct AppConstants {
    struct App {
        static let name = "AirSight"
        static let version = "1.0.0"
        static let buildNumber = "1"
    }
    
    struct Location {
        static let defaultLatitude = 54.8667
        static let defaultLongitude = 69.15
        static let defaultCity = "Петропавловск"
    }
    
    struct AQI {
        static let goodThreshold = 50
        static let moderateThreshold = 100
        static let unhealthyThreshold = 150
        static let veryUnhealthyThreshold = 200
        static let hazardousThreshold = 300
    }
    
    struct Cache {
        static let expirationTime: TimeInterval = 900
        static let maxHistoricalDays = 365
    }
    
    struct UI {
        static let animationDuration = 0.3
        static let cornerRadius: CGFloat = 12
        static let padding: CGFloat = 16
    }
    
    struct Notifications {
        static let dailyForecastIdentifier = "daily-forecast"
        static let aqiAlertIdentifier = "aqi-alert"
        static let defaultNotificationTime = 8
    }
}
