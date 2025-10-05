import Foundation

struct DateFormatterHelper {
    static let shared = DateFormatterHelper()
    
    private let timeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    private let dateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    private let dateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    private let shortDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "dd.MM"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    private let weekdayFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "EEEE"
        formatter.locale = Locale(identifier: "ru_RU")
        return formatter
    }()
    
    func formatTime(_ date: Date) -> String {
        timeFormatter.string(from: date)
    }
    
    func formatDate(_ date: Date) -> String {
        dateFormatter.string(from: date)
    }
    
    func formatDateTime(_ date: Date) -> String {
        dateTimeFormatter.string(from: date)
    }
    
    func formatShortDate(_ date: Date) -> String {
        shortDateFormatter.string(from: date)
    }
    
    func formatWeekday(_ date: Date) -> String {
        weekdayFormatter.string(from: date).capitalized
    }
    
    func formatRelativeTime(_ date: Date) -> String {
        let calendar = Calendar.current
        let now = Date()
        
        if calendar.isDateInToday(date) {
            return "Сегодня, \(formatTime(date))"
        } else if calendar.isDateInYesterday(date) {
            return "Вчера, \(formatTime(date))"
        } else if calendar.isDateInTomorrow(date) {
            return "Завтра, \(formatTime(date))"
        } else {
            return formatDateTime(date)
        }
    }
}
