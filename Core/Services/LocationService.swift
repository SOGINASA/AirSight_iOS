import Foundation
import CoreLocation
import Combine

final class LocationService: NSObject, ObservableObject {

    @Published var currentLocation: Location?
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    @Published var errorMessage: String?

    private let locationManager = CLLocationManager()

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
    }

    // MARK: - Public

    func requestLocation() {
        switch CLLocationManager.authorizationStatus() {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()
        case .denied, .restricted:
            errorMessage = "Доступ к геолокации запрещён"
        @unknown default:
            break
        }
    }

    func reverseGeocode(coordinate: CLLocationCoordinate2D) async -> Location? {
        let geocoder = CLGeocoder()
        let clLocation = CLLocation(latitude: coordinate.latitude, longitude: coordinate.longitude)

        do {
            let placemarks = try await geocoder.reverseGeocodeLocation(clLocation)
            guard let p = placemarks.first else { return nil }

            let city = p.locality ?? p.administrativeArea ?? "Unknown"
            let countryCode = p.isoCountryCode ?? p.country ?? ""
            let displayName: String = countryCode.isEmpty ? city : "\(city), \(countryCode)"

            return Location(
                name: displayName,
                latitude: coordinate.latitude,
                longitude: coordinate.longitude
            )
        } catch {
            await MainActor.run {
                self.errorMessage = "Не удалось определить местоположение"
            }
            return nil
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationService: CLLocationManagerDelegate {
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus

        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            locationManager.requestLocation()
        case .denied, .restricted:
            errorMessage = "Доступ к геолокации запрещён"
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let loc = locations.first else { return }
        Task {
            let geo = await reverseGeocode(coordinate: loc.coordinate)
            await MainActor.run {
                self.currentLocation = geo
            }
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        errorMessage = "Ошибка получения координат: \(error.localizedDescription)"
    }
}
