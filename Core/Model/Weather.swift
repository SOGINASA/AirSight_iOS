import Foundation

struct WeatherForecast: Codable {
    let days: [DayWeather]
    
    init(from response: OpenMeteoResponse) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        
        self.days = zip(response.daily.time.indices, response.daily.time).map { index, dateString in
            let date = dateFormatter.date(from: dateString) ?? Date()
            
            return DayWeather(
                date: date,
                tempMax: response.daily.temperature_2m_max[index],
                tempMin: response.daily.temperature_2m_min[index],
                weatherCode: response.daily.weathercode[index],
                humidity: Int(response.daily.relative_humidity_2m_max[index]),
                windSpeed: response.daily.windspeed_10m_max[index]
            )
        }
    }
}

struct DayWeather: Identifiable, Codable {
    let id = UUID()
    let date: Date
    let tempMax: Double
    let tempMin: Double
    let weatherCode: Int
    let humidity: Int
    let windSpeed: Double
    
    enum CodingKeys: String, CodingKey {
        case date, tempMax, tempMin, weatherCode, humidity, windSpeed
    }
    
    var description: String {
        switch weatherCode {
        case 0: return "Ясно"
        case 1: return "Преимущественно ясно"
        case 2: return "Переменная облачность"
        case 3: return "Облачно"
        case 45, 48: return "Туман"
        case 51, 53, 55: return "Морось"
        case 61, 63, 65: return "Дождь"
        case 71, 73, 75: return "Снег"
        case 77: return "Снежная крупа"
        case 80, 81, 82: return "Ливень"
        case 85, 86: return "Снегопад"
        case 95: return "Гроза"
        case 96, 99: return "Гроза с градом"
        default: return "Неизвестно"
        }
    }
    
    var icon: String {
        switch weatherCode {
        case 0: return "01d"
        case 1: return "02d"
        case 2: return "03d"
        case 3: return "04d"
        case 45, 48: return "50d"
        case 51, 53, 55: return "09d"
        case 61, 63, 65: return "10d"
        case 71, 73, 75, 77, 85, 86: return "13d"
        case 80, 81, 82: return "09d"
        case 95, 96, 99: return "11d"
        default: return "03d"
        }
    }
}

struct OpenMeteoResponse: Codable {
    let daily: Daily
    
    struct Daily: Codable {
        let time: [String]
        let temperature_2m_max: [Double]
        let temperature_2m_min: [Double]
        let weathercode: [Int]
        let windspeed_10m_max: [Double]
        let relative_humidity_2m_max: [Double]
    }
}
