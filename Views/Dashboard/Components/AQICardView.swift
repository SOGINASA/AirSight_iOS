import SwiftUI

struct AQICardView: View {
    let airQuality: AirQuality
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    // Было: airQuality.location.name
                    Text(airQuality.locationName)
                        .font(.headline)
                        .foregroundColor(.white)
                    
                    Text(airQuality.timestamp.formatted(date: .omitted, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.gray)
                }
                
                Spacer()
                
                Image(systemName: "location.fill")
                    .foregroundColor(Color(red: 0.3, green: 0.5, blue: 1.0))
            }
            
            ZStack {
                Circle()
                    .fill(aqiGradient)
                    .frame(width: 140, height: 140)
                
                VStack(spacing: 4) {
                    Text("\(airQuality.aqi)")
                        .font(.system(size: 50, weight: .bold))
                        .foregroundColor(.white)
                    
                    Text(airQuality.qualityLevel)
                        .font(.caption)
                        .foregroundColor(.white)
                }
            }
            
            Text(airQuality.recommendation)
                .font(.subheadline)
                .foregroundColor(.gray)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
        }
        .padding()
        .background(Color.white.opacity(0.1))
        .cornerRadius(20)
    }
    
    private var aqiGradient: LinearGradient {
        let colors: [Color]
        switch airQuality.aqi {
        case 0...50:    colors = [.green, .green.opacity(0.7)]
        case 51...100:  colors = [.yellow, .yellow.opacity(0.7)]
        case 101...150: colors = [.orange, .orange.opacity(0.7)]
        case 151...200: colors = [.red, .red.opacity(0.7)]
        default:        colors = [.purple, .purple.opacity(0.7)]
        }
        return LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing)
    }
}
