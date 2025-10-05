import SwiftUI

struct GradientBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.1, green: 0.1, blue: 0.2),
                Color(red: 0.05, green: 0.15, blue: 0.3),
                Color(red: 0.1, green: 0.2, blue: 0.4)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
}

struct AQIGradientBackground: View {
    let aqi: Int
    
    var body: some View {
        LinearGradient(
            colors: gradientColors,
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
    }
    
    var gradientColors: [Color] {
        switch aqi {
        case 0...50:
            return [Color.green.opacity(0.3), Color.green.opacity(0.1)]
        case 51...100:
            return [Color.yellow.opacity(0.3), Color.yellow.opacity(0.1)]
        case 101...150:
            return [Color.orange.opacity(0.3), Color.orange.opacity(0.1)]
        case 151...200:
            return [Color.red.opacity(0.3), Color.red.opacity(0.1)]
        default:
            return [Color.purple.opacity(0.3), Color.purple.opacity(0.1)]
        }
    }
}
