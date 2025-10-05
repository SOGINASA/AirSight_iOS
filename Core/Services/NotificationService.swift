import Foundation
import UserNotifications

class NotificationService: ObservableObject {
    @Published var isAuthorized = false
    
    func requestAuthorization() async {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .sound, .badge])
            
            await MainActor.run {
                self.isAuthorized = granted
            }
        } catch {
            print("Ошибка запроса разрешения уведомлений: \(error)")
        }
    }
    
    func scheduleAirQualityAlert(for airQuality: AirQuality) {
        guard airQuality.aqi > 100 else { return }
        
        let content = UNMutableNotificationContent()
        content.title = "⚠️ Качество воздуха ухудшилось"
        content.body = "AQI: \(airQuality.aqi) - \(airQuality.qualityLevel). \(airQuality.recommendation)"
        content.sound = .default
        
        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        
        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Ошибка отправки уведомления: \(error)")
            }
        }
    }
    
    func scheduleDailyForecast(forecast: Forecast) {
        let content = UNMutableNotificationContent()
        content.title = "🌤️ Прогноз качества воздуха"
        content.body = "Завтра AQI: \(forecast.aqi) - \(forecast.qualityLevel)"
        content.sound = .default
        
        var dateComponents = DateComponents()
        dateComponents.hour = 8
        dateComponents.minute = 0
        
        let trigger = UNCalendarNotificationTrigger(dateMatching: dateComponents, repeats: true)
        
        let request = UNNotificationRequest(
            identifier: "daily-forecast",
            content: content,
            trigger: trigger
        )
        
        UNUserNotificationCenter.current().add(request)
    }
}
