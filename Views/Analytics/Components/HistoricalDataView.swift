import SwiftUI

struct HistoricalDataView: View {
    let data: [AirQuality]
    
    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                ForEach(data) { airQuality in
                    HStack(spacing: 16) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(airQuality.timestamp.formatted(date: .abbreviated, time: .omitted))
                                .font(.caption)
                                .foregroundColor(.gray)
                            
                            Text(airQuality.timestamp.formatted(date: .omitted, time: .shortened))
                                .font(.caption2)
                                .foregroundColor(.gray)
                        }
                        .frame(width: 80, alignment: .leading)
                        
                        Divider()
                        
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("AQI:")
                                    .foregroundColor(.gray)
                                Spacer()
                                Text("\(airQuality.aqi)")
                                    .fontWeight(.bold)
                                    .foregroundColor(aqiColor(airQuality.aqi))
                            }
                            
                            HStack(spacing: 12) {
                                ForEach(airQuality.pollutants.prefix(3)) { pollutant in
                                    VStack(spacing: 4) {
                                        Text(pollutant.type.rawValue)
                                            .font(.caption2)
                                            .foregroundColor(.gray)
                                        Text("\(Int(pollutant.value))")
                                            .font(.caption)
                                            .fontWeight(.semibold)
                                            .foregroundColor(.white)
                                    }
                                }
                            }
                        }
                        
                        Spacer()
                        
                        Image(systemName: "chevron.right")
                            .foregroundColor(.gray)
                            .font(.caption)
                    }
                    .padding()
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                }
            }
            .padding()
        }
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
