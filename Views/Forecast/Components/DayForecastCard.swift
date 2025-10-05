import SwiftUI

struct DayForecastCard: View {
    let forecast: Forecast
    
    var body: some View {
        VStack(spacing: 12) {
            Text(forecast.date.formatted(.dateTime.weekday(.wide)))
                .font(.headline)
                .foregroundColor(.white)
            
            Text(forecast.date.formatted(.dateTime.day().month()))
                .font(.caption)
                .foregroundColor(.gray)
            
            ZStack {
                Circle()
                    .fill(aqiGradient)
                    .frame(width: 80, height: 80)
                
                VStack(spacing: 2) {
                    Text("\(forecast.aqi)")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                    
                    Text("AQI")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                }
            }
            
            Text(forecast.qualityLevel)
                .font(.caption)
                .foregroundColor(.gray)
            
            HStack(spacing: 8) {
                Image(systemName: "arrow.up")
                    .font(.caption2)
                    .foregroundColor(.red)
                Text("\(forecast.maxAQI)")
                    .font(.caption)
                    .foregroundColor(.white)
                
                Image(systemName: "arrow.down")
                    .font(.caption2)
                    .foregroundColor(.green)
                Text("\(forecast.minAQI)")
                    .font(.caption)
                    .foregroundColor(.white)
            }
            
            if let temp = forecast.temperature {
                HStack(spacing: 4) {
                    Image(systemName: "thermometer")
                        .font(.caption)
                        .foregroundColor(.blue)
                    Text("\(Int(temp))°C")
                        .font(.caption)
                        .foregroundColor(.gray)
                }
            }
        }
        .padding()
        .frame(width: 140)
        .background(Color.white.opacity(0.05))
        .cornerRadius(16)
    }
    
    var aqiGradient: LinearGradient {
        let colors: [Color]
        
        switch forecast.aqi {
        case 0...50:
            colors = [.green, .green.opacity(0.7)]
        case 51...100:
            colors = [.yellow, .yellow.opacity(0.7)]
        case 101...150:
            colors = [.orange, .orange.opacity(0.7)]
        case 151...200:
            colors = [.red, .red.opacity(0.7)]
        default:
            colors = [.purple, .purple.opacity(0.7)]
        }
        
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
