import Foundation
import CoreLocation

@MainActor
final class HomeViewModel: ObservableObject {
    @Published var currentAirQuality: AirQuality?
    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let api = APIService.shared

    func loadData(for location: Location) async {
        await refresh(for: location)
    }

    func refresh(for location: Location) async {
        isLoading = true
        errorMessage = nil
        do {
            let data = try await api.fetchCurrentAirQuality(for: location)
            self.currentAirQuality = data
        } catch {
            self.errorMessage = "Не удалось загрузить данные. Повторите попытку."
        }
        isLoading = false
    }
}
