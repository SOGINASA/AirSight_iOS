import Foundation
import Combine

@MainActor
final class AnalyticsViewModel: ObservableObject {
    
    // совместимость со старым названием
    typealias PollutantCode = PollutantType

    @Published private(set) var airQuality: AirQuality?
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?

    enum TimeRange: CaseIterable { case days7, days30, days90 }
    @Published var timeRange: TimeRange = .days7 { didSet { regenerateSeries() } }

    @Published private(set) var timeSeries: [TimePoint] = []
    @Published private(set) var pollutantPie: [PollutantSlice] = []
    @Published private(set) var aqiStats: AQIStats?
    @Published private(set) var aqiDistribution: [AQIBucket] = []

    private let api = APIService.shared

    func load(for location: Location) async { await load(for: location.name) }

    func refresh() { regenerateAll() }

    private func load(for locationName: String) async {
        isLoading = true
        errorMessage = nil
        do {
            let aq = try await api.fetchCurrentAirQuality(for: locationName)
            airQuality = aq
            regenerateAll()
        } catch {
            errorMessage = (error as NSError).localizedDescription
        }
        isLoading = false
    }

    private func regenerateAll() {
        regenerateSeries()
        buildPollutantPie()
        buildAQIStats()
        buildAQIDistribution()
    }

    private func regenerateSeries() {
        guard let aq = airQuality else { timeSeries = []; return }

        let baseAQI = aq.aqi
        let pm25 = value(for: .pm25) ?? 18.0
        let no2  = value(for: .no2)  ?? 24.0
        let o3   = value(for: .o3)   ?? 95.0
        let co   = value(for: .co)   ?? 0.8

        let pointsCount: Int
        let hoursStep: Int
        switch timeRange {
        case .days7:  pointsCount = 28; hoursStep = 6
        case .days30: pointsCount = 30; hoursStep = 24
        case .days90: pointsCount = 45; hoursStep = 48
        }

        var series: [TimePoint] = []
        series.reserveCapacity(pointsCount)

        for i in stride(from: pointsCount - 1, through: 0, by: -1) {
            let date = Calendar.current.date(byAdding: .hour, value: -(i * hoursStep), to: Date()) ?? Date()

            let variation = Double.random(in: -30...30)
            let aqi = max(0, baseAQI + Int(variation))

            func jitter(_ base: Double, spread: ClosedRange<Double>) -> Double {
                let factor = Double.random(in: spread)
                return (base * factor).rounded(to: 2)
            }

            series.append(
                TimePoint(
                    time: date,
                    aqi: aqi,
                    pm25: jitter(pm25, spread: 0.7...1.3),
                    no2:  jitter(no2,  spread: 0.7...1.3),
                    o3:   jitter(o3,   spread: 0.7...1.3),
                    co:   jitter(co,   spread: 0.7...1.3).rounded(to: 2)
                )
            )
        }

        timeSeries = series
    }

    private func buildPollutantPie() {
        guard airQuality != nil else { pollutantPie = []; return }
        pollutantPie = [
            .init(name: "PM2.5", value: (value(for: .pm25) ?? 18.0).rounded(to: 1)),
            .init(name: "NO₂",   value: (value(for: .no2)  ?? 24.0).rounded(to: 1)),
            .init(name: "O₃",    value: (value(for: .o3)   ?? 95.0).rounded(to: 1)),
            .init(name: "CO",    value: (value(for: .co)   ?? 0.8).rounded(to: 2))
        ]
    }

    private func buildAQIStats() {
        guard !timeSeries.isEmpty else { aqiStats = nil; return }
        let values = timeSeries.map { $0.aqi }
        let avg = Double(values.reduce(0, +)) / Double(values.count)
        let maxV = values.max() ?? 0
        let minV = values.min() ?? 0
        let good = values.filter { $0 <= 100 }.count
        aqiStats = .init(average: Int(avg.rounded()),
                         max: maxV,
                         min: minV,
                         goodPercentage: Int((Double(good) / Double(values.count) * 100).rounded()))
    }

    private func buildAQIDistribution() {
        guard !timeSeries.isEmpty else { aqiDistribution = []; return }
        var buckets: [String: Int] = [
            "Отличное (0-50)": 0, "Хорошее (51-100)": 0, "Умеренное (101-150)": 0,
            "Плохое (151-200)": 0, "Очень плохое (201-300)": 0, "Опасное (300+)": 0
        ]
        timeSeries.forEach { point in
            switch point.aqi {
            case ...50: buckets["Отличное (0-50)", default: 0] += 1
            case 51...100: buckets["Хорошее (51-100)", default: 0] += 1
            case 101...150: buckets["Умеренное (101-150)", default: 0] += 1
            case 151...200: buckets["Плохое (151-200)", default: 0] += 1
            case 201...300: buckets["Очень плохое (201-300)", default: 0] += 1
            default: buckets["Опасное (300+)", default: 0] += 1
            }
        }
        let total = max(1, timeSeries.count)
        aqiDistribution = buckets.map { name, value in
            .init(name: name, value: value, percentage: Int((Double(value) / Double(total) * 100).rounded()))
        }.sorted { $0.name < $1.name }
    }

    private func value(for code: PollutantCode) -> Double? {
        guard let aq = airQuality else { return nil }
        // В твоей модели Pollutant поле называется `type`, не `code`
        return aq.pollutants.first { $0.type == code }?.value
    }

}

// MARK: - DTOs

struct TimePoint: Identifiable, Hashable {
    let id = UUID()
    let time: Date
    let aqi: Int
    let pm25: Double
    let no2: Double
    let o3: Double
    let co: Double
}

struct PollutantSlice: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let value: Double
}

struct AQIStats: Equatable {
    let average: Int
    let max: Int
    let min: Int
    let goodPercentage: Int
}

struct AQIBucket: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let value: Int
    let percentage: Int
}

private extension Double {
    func rounded(to places: Int) -> Double {
        let p = pow(10.0, Double(places))
        return (self * p).rounded() / p
    }
}
