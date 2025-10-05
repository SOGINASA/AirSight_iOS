import Foundation
import Combine

@MainActor
class SettingsViewModel: ObservableObject {
    @Published var notificationsEnabled: Bool {
        didSet {
            cacheService.saveNotificationSettings(notificationsEnabled)
        }
    }
    
    @Published var darkModeEnabled: Bool {
        didSet {
            cacheService.saveThemePreference(darkModeEnabled)
        }
    }
    
    @Published var favoriteLocations: [Location] = []
    @Published var cacheSize: String = "0 KB"
    
    private let cacheService = CacheService.shared
    private let notificationService = NotificationService()
    
    init() {
        self.notificationsEnabled = cacheService.getNotificationSettings()
        self.darkModeEnabled = cacheService.getThemePreference()
        self.favoriteLocations = cacheService.getFavoriteLocations()
        updateCacheSize()
    }
    
    func toggleNotifications() async {
        notificationsEnabled.toggle()
        if notificationsEnabled {
            await notificationService.requestAuthorization()
        }
    }
    
    func toggleDarkMode() {
        darkModeEnabled.toggle()
    }
    
    func addFavoriteLocation(_ location: Location) {
        cacheService.addFavoriteLocation(location)
        favoriteLocations = cacheService.getFavoriteLocations()
    }
    
    func removeFavoriteLocation(_ location: Location) {
        cacheService.removeFavoriteLocation(location)
        favoriteLocations = cacheService.getFavoriteLocations()
    }
    
    func clearCache() {
        cacheService.clearCache()
        updateCacheSize()
    }
    
    func updateCacheSize() {
        cacheSize = cacheService.getCacheSize()
    }
}
