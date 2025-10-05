import SwiftUI

struct PollutantRowView: View {
    let pollutant: Pollutant
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: pollutant.type.icon)
                .font(.title2)
                .foregroundColor(levelColor)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(pollutant.type.rawValue)
                    .font(.headline)
                    .foregroundColor(.white)
                
                Text(pollutant.level.rawValue)
                    .font(.caption)
                    .foregroundColor(.gray)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("\(Int(pollutant.value))")
                    .font(.title3)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                
                Text(pollutant.type.unit)
                    .font(.caption2)
                    .foregroundColor(.gray)
            }
            
            levelIndicator
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }
    
    var levelColor: Color {
        switch pollutant.level {
        case .good: return .green
        case .moderate: return .yellow
        case .unhealthy: return .orange
        case .hazardous: return .red
        }
    }
    
    var levelIndicator: some View {
        Circle()
            .fill(levelColor)
            .frame(width: 12, height: 12)
    }
}
