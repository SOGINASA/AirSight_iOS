import SwiftUI

struct LocationSettingsView: View {
    @EnvironmentObject var locationService: LocationService
    @ObservedObject var viewModel: SettingsViewModel
    @State private var searchText = ""

    var body: some View {
        VStack(spacing: 0) {
            SearchBar(text: $searchText, placeholder: "Найти город...")
                .padding()

            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    if let current = locationService.currentLocation {
                        currentLocationSection(current)
                    }

                    favoritesSection(viewModel.favoriteLocations)

                    if locationService.authorizationStatus == .denied {
                        permissionDeniedSection
                    }
                }
                .padding(.vertical)
            }
        }
        .background(GradientBackground())
    }
}

private extension LocationSettingsView {
    // MARK: - Sections

    @ViewBuilder
    func currentLocationSection(_ loc: Location) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Текущее местоположение")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)

            HStack {
                Image(systemName: "location.fill")
                    .foregroundColor(.blue)

                VStack(alignment: .leading, spacing: 4) {
                    Text(loc.name)
                        .font(.body)
                        .foregroundColor(.white)

                    Text("\(String(format: "%.4f", loc.latitude)), \(String(format: "%.4f", loc.longitude))")
                        .font(.caption)
                        .foregroundColor(.gray)
                }

                Spacer()

                Button {
                    locationService.requestLocation()
                } label: {
                    Image(systemName: "arrow.clockwise")
                        .foregroundColor(.blue)
                }
            }
            .padding()
            .background(Color.white.opacity(0.1))
            .cornerRadius(12)
            .padding(.horizontal)
        }
    }

    @ViewBuilder
    func favoritesSection(_ favorites: [Location]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Избранные места")
                .font(.headline)
                .foregroundColor(.white)
                .padding(.horizontal)

            if favorites.isEmpty {
                Text("Нет избранных мест")
                    .foregroundColor(.gray)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color.white.opacity(0.05))
                    .cornerRadius(12)
                    .padding(.horizontal)
            } else {
                // ⬇️ ключевая правка — используем явную перегрузку id: \.id
                ForEach(favorites.indices, id: \.self) { i in
                    let location = favorites[i]
                    favoriteRow(location)
                        .padding(.horizontal)
                }
            }
        }
    }


    @ViewBuilder
    func favoriteRow(_ location: Location) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(location.name)
                    .font(.body)
                    .foregroundColor(.white)

                Text("\(String(format: "%.4f", location.latitude)), \(String(format: "%.4f", location.longitude))")
                    .font(.caption)
                    .foregroundColor(.gray)
            }

            Spacer()

            Button {
                viewModel.removeFavoriteLocation(location)
            } label: {
                Image(systemName: "trash").foregroundColor(.red)
            }
        }
        .padding()
        .background(Color.white.opacity(0.05))
        .cornerRadius(12)
    }


    var permissionDeniedSection: some View {
        VStack(spacing: 12) {
            Image(systemName: "location.slash")
                .font(.largeTitle)
                .foregroundColor(.orange)

            Text("Доступ к геолокации запрещен")
                .font(.headline)
                .foregroundColor(.white)

            Text("Разрешите доступ в настройках")
                .font(.caption)
                .foregroundColor(.gray)

            Button("Открыть настройки") {
                if let url = URL(string: UIApplication.openSettingsURLString) {
                    UIApplication.shared.open(url)
                }
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .background(Color.orange.opacity(0.1))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}
