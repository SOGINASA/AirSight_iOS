import SwiftUI
import Charts

struct TrendChartView: View {
    let data: [AirQuality]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Тренд качества воздуха")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(data) { airQuality in
                        LineMark(
                            x: .value("Дата", airQuality.timestamp),
                            y: .value("AQI", airQuality.aqi)
                        )
                        .foregroundStyle(.blue)
                        .interpolationMethod(.catmullRom)
                        
                        AreaMark(
                            x: .value("Дата", airQuality.timestamp),
                            y: .value("AQI", airQuality.aqi)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue.opacity(0.3), .blue.opacity(0.1)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .interpolationMethod(.catmullRom)
                    }
                }
                .frame(height: 200)
                .chartYAxis {
                    AxisMarks(position: .leading)
                }
                .padding()
            }
            
            HStack(spacing: 20) {
                StatCard(
                    title: "Средний",
                    value: "\(averageAQI)",
                    color: .blue
                )
                
                StatCard(
                    title: "Максимум",
                    value: "\(maxAQI)",
                    color: .red
                )
                
                StatCard(
                    title: "Минимум",
                    value: "\(minAQI)",
                    color: .green
                )
            }
            .padding(.horizontal)
            
            trendIndicator
                .padding()
        }
    }
    
    var averageAQI: Int {
        guard !data.isEmpty else { return 0 }
        let sum = data.reduce(0) { $0 + $1.aqi }
        return sum / data.count
    }
    
    var maxAQI: Int {
        data.map { $0.aqi }.max() ?? 0
    }
    
    var minAQI: Int {
        data.map { $0.aqi }.min() ?? 0
    }
    
    var trendIndicator: some View {
        HStack {
            if let first = data.first, let last = data.last {
                let change = last.aqi - first.aqi
                
                Image(systemName: change > 0 ? "arrow.up.right" : "arrow.down.right")
                    .foregroundColor(change > 0 ? .red : .green)
                
                Text(change > 0 ? "Ухудшение" : "Улучшение")
                    .foregroundColor(.white)
                
                Text("(\(abs(change)) пунктов)")
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(12)
    }
}

struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
}
