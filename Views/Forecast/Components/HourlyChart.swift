import SwiftUI
import Charts

struct HourlyChart: View {
    let forecasts: [Forecast]
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Почасовой прогноз")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)
            
            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(forecasts) { forecast in
                        LineMark(
                            x: .value("Время", forecast.date),
                            y: .value("AQI", forecast.aqi)
                        )
                        .foregroundStyle(.blue)
                        .interpolationMethod(.catmullRom)
                        
                        PointMark(
                            x: .value("Время", forecast.date),
                            y: .value("AQI", forecast.aqi)
                        )
                        .foregroundStyle(.white)
                        .symbolSize(40)
                        
                        AreaMark(
                            x: .value("Время", forecast.date),
                            y: .value("AQI", forecast.aqi)
                        )
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.blue.opacity(0.3), .blue.opacity(0.05)],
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
                .chartXAxis {
                    AxisMarks(values: .stride(by: .day)) { value in
                        AxisValueLabel(format: .dateTime.day().month())
                    }
                }
                .padding()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(forecasts) { forecast in
                            VStack(spacing: 8) {
                                Text("\(forecast.aqi)")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                
                                Rectangle()
                                    .fill(aqiColor(forecast.aqi))
                                    .frame(width: 40, height: CGFloat(forecast.aqi) * 1.5)
                                
                                Text(forecast.date.formatted(.dateTime.day().month()))
                                    .font(.caption2)
                                    .foregroundColor(.gray)
                            }
                        }
                    }
                    .padding()
                }
            }
        }
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    func aqiColor(_ aqi: Int) -> Color {
        switch aqi {
        case 0...50: return .green
        case 51...100: return .yellow
        case 101...150: return .orange
        case 151...200: return .red
        default: return .purple
        }
    }
}
