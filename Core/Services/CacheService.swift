import Foundation

final class CacheService: ObservableObject {
    static let shared = CacheService()

    private let userDefaults = UserDefaults.standard
    private let fileManager = FileManager.default

    // MARK: - Keys (UserDefaults)
    private enum CacheKeys {
        static let lastLocation         = "last_location"
        static let favoriteLocations    = "favorite_locations"
        static let lastUpdate           = "last_update"
        static let notificationSettings = "notification_settings"
        static let themePreference      = "theme_preference"
    }

    // MARK: - Cache dir on disk
    private var cacheDirectory: URL {
        let paths = fileManager.urls(for: .cachesDirectory, in: .userDomainMask)
        return paths[0].appendingPathComponent("AirSightCache")
    }

    private init() {
        createCacheDirectoryIfNeeded()
    }

    private func createCacheDirectoryIfNeeded() {
        if !fileManager.fileExists(atPath: cacheDirectory.path) {
            try? fileManager.createDirectory(at: cacheDirectory, withIntermediateDirectories: true)
        }
    }

    // MARK: - Helpers

    /// Стабильный ключ для имени файла по локации
    private func fileKey(for location: Location) -> String {
        let lat = String(format: "%.4f", location.latitude)
        let lon = String(format: "%.4f", location.longitude)
        let cleanedName = location.name
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: "_", options: .regularExpression)
            .trimmingCharacters(in: CharacterSet(charactersIn: "_"))
        return "\(cleanedName)_\(lat)_\(lon)"
    }

    /// Равенство локаций без `Equatable`/`id`
    private func isSame(_ a: Location, _ b: Location) -> Bool {
        let tol = 0.00001
        return a.name == b.name &&
        abs(a.latitude - b.latitude) < tol &&
        abs(a.longitude - b.longitude) < tol
    }

    // MARK: - Location cache (UserDefaults)

    func saveLastLocation(_ location: Location) {
        if let encoded = try? JSONEncoder().encode(location) {
            userDefaults.set(encoded, forKey: CacheKeys.lastLocation)
        }
    }

    func getLastLocation() -> Location? {
        guard let data = userDefaults.data(forKey: CacheKeys.lastLocation) else { return nil }
        return try? JSONDecoder().decode(Location.self, from: data)
    }

    func saveFavoriteLocations(_ locations: [Location]) {
        if let encoded = try? JSONEncoder().encode(locations) {
            userDefaults.set(encoded, forKey: CacheKeys.favoriteLocations)
        }
    }

    func getFavoriteLocations() -> [Location] {
        guard let data = userDefaults.data(forKey: CacheKeys.favoriteLocations) else { return [] }
        return (try? JSONDecoder().decode([Location].self, from: data)) ?? []
    }

    func addFavoriteLocation(_ location: Location) {
        var favorites = getFavoriteLocations()
        if !favorites.contains(where: { isSame($0, location) }) {
            favorites.append(location)
            saveFavoriteLocations(favorites)
        }
    }

    func removeFavoriteLocation(_ location: Location) {
        var favorites = getFavoriteLocations()
        favorites.removeAll { isSame($0, location) }
        saveFavoriteLocations(favorites)
    }

    // MARK: - Air Quality cache (files)

    /// Сохраняем текущие данные качества воздуха для конкретной локации
    func saveAirQuality(_ airQuality: AirQuality, for location: Location) {
        let filename = "airquality_\(fileKey(for: location)).json"
        let fileURL = cacheDirectory.appendingPathComponent(filename)

        if let encoded = try? JSONEncoder().encode(airQuality) {
            try? encoded.write(to: fileURL)
            userDefaults.set(Date(), forKey: CacheKeys.lastUpdate)
        }
    }

    /// Читаем данные качества воздуха по локации
    func getAirQuality(for location: Location) -> AirQuality? {
        let filename = "airquality_\(fileKey(for: location)).json"
        let fileURL = cacheDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode(AirQuality.self, from: data)
    }

    // MARK: - Forecast cache (files)

    func saveForecast(_ forecasts: [Forecast], for location: Location) {
        let filename = "forecast_\(fileKey(for: location)).json"
        let fileURL = cacheDirectory.appendingPathComponent(filename)
        if let encoded = try? JSONEncoder().encode(forecasts) {
            try? encoded.write(to: fileURL)
        }
    }

    func getForecast(for location: Location) -> [Forecast]? {
        let filename = "forecast_\(fileKey(for: location)).json"
        let fileURL = cacheDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode([Forecast].self, from: data)
    }

    // MARK: - Historical data cache (files)

    func saveHistoricalData(_ data: [AirQuality], for location: Location) {
        let filename = "historical_\(fileKey(for: location)).json"
        let fileURL = cacheDirectory.appendingPathComponent(filename)
        if let encoded = try? JSONEncoder().encode(data) {
            try? encoded.write(to: fileURL)
        }
    }

    func getHistoricalData(for location: Location) -> [AirQuality]? {
        let filename = "historical_\(fileKey(for: location)).json"
        let fileURL = cacheDirectory.appendingPathComponent(filename)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return try? JSONDecoder().decode([AirQuality].self, from: data)
    }

    // MARK: - Settings (UserDefaults)

    func saveNotificationSettings(_ enabled: Bool) {
        userDefaults.set(enabled, forKey: CacheKeys.notificationSettings)
    }

    func getNotificationSettings() -> Bool {
        userDefaults.bool(forKey: CacheKeys.notificationSettings)
    }

    func saveThemePreference(_ isDark: Bool) {
        userDefaults.set(isDark, forKey: CacheKeys.themePreference)
    }

    func getThemePreference() -> Bool {
        userDefaults.bool(forKey: CacheKeys.themePreference)
    }

    // MARK: - Cache management

    func getLastUpdateDate() -> Date? {
        userDefaults.object(forKey: CacheKeys.lastUpdate) as? Date
    }

    /// 15 минут по умолчанию
    func isCacheExpired(maxAge: TimeInterval = 900) -> Bool {
        guard let last = getLastUpdateDate() else { return true }
        return Date().timeIntervalSince(last) > maxAge
    }

    func clearCache() {
        // Файлы
        if let files = try? fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: nil) {
            for file in files { try? fileManager.removeItem(at: file) }
        }
        // UserDefaults (сохраним избранные)
        let favorites = getFavoriteLocations()
        userDefaults.removeObject(forKey: CacheKeys.lastLocation)
        userDefaults.removeObject(forKey: CacheKeys.lastUpdate)
        saveFavoriteLocations(favorites)
    }

    func getCacheSize() -> String {
        var total: UInt64 = 0
        if let files = try? fileManager.contentsOfDirectory(at: cacheDirectory, includingPropertiesForKeys: [.fileSizeKey]) {
            for file in files {
                if let attrs = try? fileManager.attributesOfItem(atPath: file.path),
                   let size = attrs[.size] as? UInt64 {
                    total += size
                }
            }
        }
        return ByteCountFormatter.string(fromByteCount: Int64(total), countStyle: .file)
    }

    // MARK: - Offline helpers

    func hasOfflineData(for location: Location) -> Bool {
        getAirQuality(for: location) != nil
    }

    func getOfflineData(for location: Location) -> (airQuality: AirQuality?, forecast: [Forecast]?, historical: [AirQuality]?) {
        (
            airQuality: getAirQuality(for: location),
            forecast: getForecast(for: location),
            historical: getHistoricalData(for: location)
        )
    }
}

// MARK: - Convenience API

extension CacheService {
    /// Быстро сохранить всё для локации
    func quickSave(airQuality: AirQuality, for location: Location, forecast: [Forecast]? = nil) {
        saveAirQuality(airQuality, for: location)
        saveLastLocation(location)
        if let forecast { saveForecast(forecast, for: location) }
    }

    /// Быстро прочитать, если кэш ещё свежий
    func quickLoad(for location: Location) -> AirQuality? {
        guard !isCacheExpired() else { return nil }
        return getAirQuality(for: location)
    }
}
