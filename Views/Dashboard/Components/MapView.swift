import SwiftUI
import MapKit

struct MapView: View {
    let locations: [AirQuality]
    @Binding var selectedLocation: Location?
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 54.8667, longitude: 69.15),
        span: MKCoordinateSpan(latitudeDelta: 5, longitudeDelta: 5)
    )
    
    var body: some View {
        Map(
            coordinateRegion: $region,
            annotationItems: locations
        ) { aq in
            // ВНИМАНИЕ: одно выражение, без промежуточных let!
            MapAnnotation(coordinate: makeLocation(from: aq).coordinate) {
                Button {
                    selectedLocation = makeLocation(from: aq)
                } label: {
                    VStack(spacing: 4) {
                        ZStack {
                            Circle()
                                .fill(aqiColor(aq.aqi))
                                .frame(width: 40, height: 40)
                                .shadow(radius: 4)
                            
                            Text("\(aq.aqi)")
                                .font(.caption)
                                .fontWeight(.bold)
                                .foregroundColor(.white)
                        }
                        Text(makeLocation(from: aq).name)
                            .font(.caption2)
                            .foregroundColor(.white)
                            .padding(4)
                            .background(Color.black.opacity(0.7))
                            .cornerRadius(4)
                    }
                }
            }
        }
        .onAppear {
            if let first = locations.first {
                region.center = makeLocation(from: first).coordinate
            }
        }
    }
    
    private func aqiColor(_ aqi: Int) -> Color {
        switch aqi {
        case 0...50:    return .green
        case 51...100:  return .yellow
        case 101...150: return .orange
        case 151...200: return .red
        default:        return .purple
        }
    }
    
    private func makeLocation(from aq: AirQuality) -> Location {
        // Сейчас координаты суррогатные, пока в AirQuality их нет.
        Location(
            name: aq.locationName,
            latitude: 54.8667,
            longitude: 69.15
        )
    }
}
