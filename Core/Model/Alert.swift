import Foundation

struct AirQualityAlert: Identifiable, Codable {
    let id: UUID
    let title: String
    let message: String
    let severity: AlertSeverity
    let timestamp: Date
    let location: Location
    let aqi: Int
    
    init(
        id: UUID = UUID(),
        title: String,
        message: String,
        severity: AlertSeverity,
        timestamp: Date = Date(),
        location: Location,
        aqi: Int
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.severity = severity
        self.timestamp = timestamp
        self.location = location
        self.aqi = aqi
    }
}

enum AlertSeverity: String, Codable {
    case info = "Информация"
    case warning = "Предупреждение"
    case danger = "Опасность"
    case critical = "Критично"
    
    var icon: String {
        switch self {
        case .info: return "info.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .danger: return "exclamationmark.octagon.fill"
        case .critical: return "xmark.octagon.fill"
        }
    }
    
    var color: String {
        switch self {
        case .info: return "blue"
        case .warning: return "yellow"
        case .danger: return "orange"
        case .critical: return "red"
        }
    }
}
