import Foundation

@MainActor
final class DashboardViewModel: ObservableObject {
    @Published var airQuality: AirQuality?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private let api = APIService.shared

    func load(for location: Location) async {
        isLoading = true; errorMessage = nil
        do {
            airQuality = try await api.fetchCurrentAirQuality(for: location)
        } catch {
            errorMessage = "Ошибка загрузки панели"
        }
        isLoading = false
    }
}
